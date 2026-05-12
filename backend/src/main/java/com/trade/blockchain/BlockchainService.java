package com.trade.blockchain;

import com.trade.entity.TradeOrder;
import org.fisco.bcos.sdk.BcosSDK;
import org.fisco.bcos.sdk.client.Client;
import org.fisco.bcos.sdk.crypto.keypair.CryptoKeyPair;
import org.fisco.bcos.sdk.transaction.manager.AssembleTransactionProcessor;
import org.fisco.bcos.sdk.transaction.manager.TransactionProcessorFactory;
import org.fisco.bcos.sdk.transaction.model.dto.TransactionResponse;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.core.io.Resource;
import org.springframework.core.io.ResourceLoader;
import org.springframework.stereotype.Service;

import javax.annotation.PostConstruct;
import java.io.File;
import java.io.IOException;
import java.math.BigInteger;
import java.nio.file.*;
import java.util.Arrays;
import java.util.List;
import java.util.stream.Collectors;
import java.util.stream.Stream;

@Service
public class BlockchainService {

    private static final Logger logger = LoggerFactory.getLogger(BlockchainService.class);

    @Value("${fisco.bcos.config-file}")
    private String configFile;

    @Value("${fisco.bcos.group-id:1}")
    private int groupId;

    @Value("${fisco.bcos.contract-address:}")
    private String contractAddress;

    private final ResourceLoader resourceLoader;

    private String abiDirPath;
    private String binDirPath;

    private BcosSDK bcosSDK;
    private Client client;
    private AssembleTransactionProcessor txProcessor;
    private CryptoKeyPair keyPair;

    private File tempConfigDir;

    public BlockchainService(ResourceLoader resourceLoader) {
        this.resourceLoader = resourceLoader;
    }

    @PostConstruct
    public void init() throws Exception {
        String resolvedConfigPath = resolveAndExtractConfig(configFile);
        logger.info("====================================");
        logger.info("FISCO BCOS 初始化开始...");
        logger.info("配置文件路径: {}", resolvedConfigPath);
        logger.info("ABI 目录路径: {}", abiDirPath);
        logger.info("BIN 目录路径: {}", binDirPath);
        logger.info("====================================");

        bcosSDK     = BcosSDK.build(resolvedConfigPath);
        client      = bcosSDK.getClient(Integer.valueOf(String.valueOf(groupId)));
        keyPair     = client.getCryptoSuite().getCryptoKeyPair();

        logger.info("正在创建 TransactionProcessor...");
        txProcessor = TransactionProcessorFactory
                .createAssembleTransactionProcessor(client, keyPair, abiDirPath, binDirPath);
        logger.info("✅ TransactionProcessor 创建成功！");
    }

    private String resolveAndExtractConfig(String configLocation) throws IOException {
        if (!configLocation.startsWith("classpath:")) {
            abiDirPath = "abi/";
            binDirPath = "abi/";
            return configLocation;
        }

        Resource configResource = resourceLoader.getResource(configLocation);
        if (!configResource.exists()) {
            throw new RuntimeException("无法找到配置文件: " + configLocation);
        }

        tempConfigDir = Files.createTempDirectory("fisco-bcos-config-").toFile();
        tempConfigDir.deleteOnExit();
        logger.info("创建临时目录: {}", tempConfigDir.getAbsolutePath());

        Files.copy(configResource.getInputStream(),
                Paths.get(tempConfigDir.getAbsolutePath(), "fisco-config.toml"),
                StandardCopyOption.REPLACE_EXISTING);

        extractResourceDirectory("conf/", tempConfigDir);
        extractResourceDirectory("abi/", tempConfigDir);

        File abiDir = new File(tempConfigDir, "abi");
        abiDirPath = abiDir.getAbsolutePath() + File.separator;
        binDirPath = abiDir.getAbsolutePath() + File.separator;

        logger.info("ABI/BIN 文件列表:");
        if (abiDir.exists() && abiDir.isDirectory()) {
            for (File file : abiDir.listFiles()) {
                logger.info("  - {} ({} bytes)", file.getName(), file.length());
            }
        }

        return new File(tempConfigDir, "fisco-config.toml").getAbsolutePath();
    }

    private void extractResourceDirectory(String resourcePath, File targetDir) throws IOException {
        try {
            Resource dirResource = resourceLoader.getResource("classpath:" + resourcePath);
            if (dirResource.exists() && dirResource.getURL().getProtocol().equals("file")) {
                File sourceDir = dirResource.getFile();
                if (sourceDir.isDirectory()) {
                    File targetSubDir = new File(targetDir, resourcePath.replace("/", ""));
                    targetSubDir.mkdirs();
                    try (Stream<Path> paths = Files.walk(sourceDir.toPath())) {
                        for (Path sourcePath : paths.collect(Collectors.toList())) {
                            if (sourcePath.toFile().isFile()) {
                                Path relativePath = sourceDir.toPath().relativize(sourcePath);
                                Path targetPath = Paths.get(targetSubDir.getAbsolutePath(), relativePath.toString());
                                targetPath.getParent().toFile().mkdirs();
                                Files.copy(sourcePath, targetPath, StandardCopyOption.REPLACE_EXISTING);
                            }
                        }
                    }
                    logger.info("✅ 已提取资源目录: {} -> {} ({} 个文件)",
                            resourcePath,
                            targetSubDir.getAbsolutePath(),
                            targetSubDir.listFiles().length);
                }
            } else {
                logger.warn("⚠️  无法提取资源目录: {} (可能在JAR包内或不存在)", resourcePath);
            }
        } catch (Exception e) {
            logger.warn("❌ 提取资源目录 {} 失败: {}", resourcePath, e.getMessage());
        }
    }

    public TradeOrder createOrderOnChain(TradeOrder order) throws Exception {
        List<Object> params = Arrays.asList(
                (Object) order.getBuyerName(),
                order.getSellerName(),
                order.getGoodsDesc(),
                BigInteger.valueOf(order.getAmount()),
                order.getDocHash() != null ? order.getDocHash() : ""
        );
        TransactionResponse response = txProcessor
                .sendTransactionAndGetResponse(contractAddress, abiDirPath + "TradeOrderSystem.abi", "createOrder", params);

        String txHash   = response.getTransactionReceipt().getTransactionHash();
        BigInteger chainId = (BigInteger) response.getReturnObject().get(0);

        order.setTxHash(txHash);
        order.setChainOrderId(chainId.longValue());
        return order;
    }

    public String updateStatusOnChain(Long chainOrderId, Integer status) throws Exception {
        if (chainOrderId == null || chainOrderId <= 0) return null;
        List<Object> params = Arrays.asList(
                (Object) BigInteger.valueOf(chainOrderId),
                BigInteger.valueOf(status)
        );
        TransactionResponse response = txProcessor
                .sendTransactionAndGetResponse(contractAddress, abiDirPath + "TradeOrderSystem.abi", "updateStatus", params);
        return response.getTransactionReceipt().getTransactionHash();
    }

    public List<Object> queryOrderFromChain(Long chainOrderId) throws Exception {
        if (chainOrderId == null || chainOrderId <= 0) return null;
        List<Object> params = Arrays.asList((Object) BigInteger.valueOf(chainOrderId));
        TransactionResponse response = txProcessor
                .sendTransactionAndGetResponse(contractAddress, abiDirPath + "TradeOrderSystem.abi", "getOrder", params);
        if (response.getTransactionReceipt().isStatusOK()) {
            return response.getReturnObject();
        }
        return null;
    }
}
