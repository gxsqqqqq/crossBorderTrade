package com.trade.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.trade.blockchain.BlockchainService;
import com.trade.dto.CreateOrderRequest;
import com.trade.entity.TradeOrder;
import com.trade.mapper.OrderMapper;
import com.trade.service.OrderService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.List;

@Service
public class OrderServiceImpl extends ServiceImpl<OrderMapper, TradeOrder> implements OrderService {

    @Autowired
    private BlockchainService blockchainService;

    @Override
    public List<TradeOrder> listOrders(Integer status) {
        LambdaQueryWrapper<TradeOrder> wrapper = new LambdaQueryWrapper<>();
        wrapper.eq(status != null, TradeOrder::getStatus, status)
               .orderByDesc(TradeOrder::getCreateTime);
        return this.list(wrapper);
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public TradeOrder createOrder(CreateOrderRequest request) {
        TradeOrder order = new TradeOrder();
        order.setOrderNo(generateOrderNo());
        order.setBuyerName(request.getBuyerName());
        order.setSellerName(request.getSellerName());
        order.setGoodsDesc(request.getGoodsDesc());
        order.setAmount(request.getAmount());
        order.setDocHash(request.getDocHash());
        order.setRemark(request.getRemark());
        order.setStatus(0);

        this.save(order);

        try {
            blockchainService.createOrderOnChain(order);
            if (order.getChainOrderId() != null) {
                baseMapper.updateStatusById(order.getId(), order.getStatus(), order.getTxHash());
            }
        } catch (Exception e) {
            System.err.println("[BlockchainService] createOrder failed: " + e.getMessage());
        }
        return order;
    }

    @Override
    public TradeOrder getOrderById(Long id) {
        return this.getById(id);
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public void updateStatus(Long id, Integer status) {
        TradeOrder existing = this.getById(id);
        if (existing == null) {
            throw new RuntimeException("订单不存在：" + id);
        }
        String txHash = null;
        try {
            txHash = blockchainService.updateStatusOnChain(existing.getChainOrderId(), status);
        } catch (Exception e) {
            System.err.println("[BlockchainService] updateStatus failed: " + e.getMessage());
        }
        baseMapper.updateStatusById(id, status, txHash);
    }

    private String generateOrderNo() {
        String ts   = LocalDateTime.now().format(DateTimeFormatter.ofPattern("yyyyMMddHHmmss"));
        int    rand = (int)(Math.random() * 900) + 100;
        return "TO" + ts + rand;
    }
}
