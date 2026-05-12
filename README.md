# 数字丝路跨境贸易供应链协同系统

> **项目名称**：crossBorderTrade  
> **版本号**：v1.0.0  
> **最后更新**：2026-05-12  
> **项目类型**：区块链 + 全栈 Web 应用  
> **适用场景**：跨境电商供应链管理、贸易订单存证、单证协同

---

## 📋 项目简介

本项目是一个基于 **FISCO BCOS 联盟链** 的数字丝路跨境贸易供应链协同系统，实现了：

- ✅ **贸易订单全生命周期管理**（创建 → 确认 → 发运 → 清关 → 结算）
- ✅ **链上存证与防篡改**（订单信息、状态变更、单证哈希锚定至区块链）
- ✅ **多角色权限控制**（买方、卖方、操作员/海关/物流/银行）
- ✅ **前后端分离架构**（Vue 3 + Spring Boot）

### 核心价值

| 特性 | 说明 |
|------|------|
| **数据可信** | 关键业务数据上链存证，不可篡改 |
| **流程透明** | 订单状态全程可追溯 |
| **降级容错** | 区块链不可用时自动降级至纯数据库模式 |
| **易于部署** | 一键初始化，支持 IDE 和 JAR 包运行 |

---

## 🏗️ 技术架构

### 整体架构图

```
┌─────────────────────────────────────────────────────────────┐
│                        用户浏览器                            │
│                   (Vue 3 + Element Plus)                    │
└───────────────────────┬─────────────────────────────────────┘
                        │ HTTP/HTTPS
                        ▼
┌─────────────────────────────────────────────────────────────┐
│                    Vite 开发服务器 (5173)                     │
│                      (代理转发 /api)                         │
└───────────────────────┬─────────────────────────────────────┘
                        │
                        ▼
┌─────────────────────────────────────────────────────────────┐
│              Spring Boot 后端服务 (8081)                     │
│  ┌──────────┐  ┌──────────┐  ┌──────────────────────────┐   │
│  │Controller│→ │ Service  │→ │  BlockchainService       │   │
│  │ (REST API)│  │(业务逻辑)│  │  (FISCO BCOS SDK 2.9.2) │   │
│  └──────────┘  └────┬─────┘  └────────────┬─────────────┘   │
│                      │                      │                │
│              ┌──────▼──────┐      ┌────────▼────────┐       │
│              │MyBatis-Plus │      │  FISCO BCOS     │       │
│              │  (ORM)      │      │  联盟链节点      │       │
│              └──────┬──────┘      └─────────────────┘       │
└─────────────────────┼───────────────────────────────────────┘
                      │
                      ▼
           ┌────────────────────┐
           │   MySQL 8.0        │
           │  (trade_system)    │
           └────────────────────┘
```

### 技术栈明细

#### 后端技术栈

| 技术 | 版本 | 用途 |
|------|------|------|
| **Java** | 8+ | 编程语言 |
| **Spring Boot** | 2.7.18 | 应用框架 |
| **MyBatis-Plus** | 3.5.5 | ORM 框架 |
| **MySQL Connector** | 最新 | 数据库驱动 |
| **Druid** | 1.2.18 | 数据库连接池 |
| **FISCO BCOS Java SDK** | 2.9.2 | 区块链交互 |
| **Lombok** | 最新 | 代码简化 |

#### 前端技术栈

| 技术 | 版本 | 用途 |
|------|------|------|
| **Vue.js** | ^3.4.0 | 前端框架 |
| **Vite** | ^5.3.0 | 构建工具 |
| **Element Plus** | ^2.7.0 | UI 组件库 |
| **Vue Router** | ^4.3.0 | 路由管理 |
| **Axios** | ^1.7.0 | HTTP 客户端 |
| **@element-plus/icons-vue** | ^2.3.1 | 图标库 |

#### 区块链层

| 组件 | 说明 |
|------|------|
| **FISCO BCOS** | 2.11+ 联国链平台 |
| **Solidity** | ^0.6.10 智能合约语言 |
| **智能合约** | TradeOrderSystem.sol（链上订单存证合约）|

---

## 📂 项目结构

```
ProRace/202604/
│
├── backend/                          # 后端项目 (Spring Boot)
│   ├── pom.xml                       # Maven 依赖配置
│   ├── src/main/java/com/trade/
│   │   ├── TradeApplication.java     # 应用启动类
│   │   ├── config/
│   │   │   ├── FiscoConfig.java      # FISCO BCOS 配置类
│   │   │   └── MyMetaObjectHandler.java  # MyBatis-Plus 自动填充
│   │   ├── controller/
│   │   │   └── OrderController.java  # 订单 REST API 控制器
│   │   ├── service/
│   │   │   ├── OrderService.java     # 订单服务接口
│   │   │   └── impl/
│   │   │       └── OrderServiceImpl.java  # 订单服务实现
│   │   ├── blockchain/
│   │   │   └── BlockchainService.java    # 区块链交互服务 ⭐核心
│   │   ├── entity/
│   │   │   └── TradeOrder.java      # 订单实体类
│   │   ├── dto/
│   │   │   ├── ApiResult.java       # 统一响应封装
│   │   │   └── CreateOrderRequest.java  # 创建订单请求 DTO
│   │   └── mapper/
│   │       ├── OrderMapper.java     # MyBatis Mapper 接口
│   │       └── ../resources/mapper/OrderMapper.xml  # SQL 映射文件
│   └── src/main/resources/
│       ├── application.yml          # Spring Boot 配置文件
│       ├── fisco-config.toml        # FISCO BCOS SDK 配置
│       ├── contract/
│       │   └── TradeOrderSystem.sol # 智能合约源码
│       ├── abi/                     # 合约 ABI/BIN 文件
│       │   ├── TradeOrderSystem.abi
│       │   └── TradeOrderSystem.bin
│       ├── conf/                    # 区块链证书
│       │   ├── ca.crt
│       │   ├── sdk.crt
│       │   └── sdk.key
│       ├── sql/init.sql             # 数据库初始化脚本
│       └── mapper/                  # MyBatis XML 映射
│
├── frontend/frontend/               # 前端项目 (Vue 3)
│   ├── package.json                 # NPM 依赖配置
│   ├── vite.config.js              # Vite 构建配置
│   ├── index.html                  # 入口 HTML
│   └── src/
│       ├── main.js                 # 应用入口
│       ├── App.vue                 # 根组件
│       ├── router/index.js         # 路由配置
│       ├── api/trade.js            # Axios API 封装
│       └── views/
│           ├── OrderList.vue       # 订单列表页
│           ├── CreateOrder.vue     # 创建订单页
│           └── OrderDetail.vue     # 订单详情页
│
└── README.md                        # 本说明文档
```

---

## 🚀 快速开始

### 环境要求

| 环境 | 要求 | 推荐版本 |
|------|------|---------|
| **JDK** | 8+ | JDK 17 或 JDK 8 |
| **Maven** | 3.6+ | 3.8.x |
| **Node.js** | 16+ | 18.x LTS |
| **MySQL** | 8.0+ | 8.0.x |
| **FISCO BCOS 节点** | 可选 | 2.11+ |

### 端口规划

| 服务 | 端口 | 说明 |
|------|------|------|
| 前端开发服务器 | `5173` | Vite HMR |
| 后端 API 服务 | `8081` | Spring Boot |
| MySQL 数据库 | `3306` | 数据存储 |
| FISCO BCOS 节点 | `20200` | 区块链通信（可选）|

---

## 📦 安装步骤

### 第一步：初始化数据库

```bash
# 1. 登录 MySQL
mysql -u root -p123456

# 2. 执行初始化脚本（创建数据库和表结构）
source backend/src/main/resources/sql/init.sql

# 或者使用命令行直接执行
mysql -u root -p123456 < backend/src/main/resources/sql/init.sql
```

**数据库信息**：
- 数据库名：`trade_system`
- 字符集：`utf8mb4`
- 默认账号：`root` / `123456`

**创建的表**：
- `trade_order` — 贸易订单主表
- `trade_document` — 单证记录表
- `order_status_log` — 状态流转日志表

---

### 第二步：启动后端服务

```bash
cd backend

# 方式 1：Maven 直接运行（推荐开发环境）
mvn spring-boot:run

# 方式 2：打包后运行
mvn clean package -DskipTests
java -jar target/trade-backend-1.0.0.jar
```

**验证后端启动成功**：

访问 `http://localhost:8081/api/orders` 应返回 JSON 数组（可能为空或包含测试数据）。

查看控制台日志应显示：
```
====================================
FISCO BCOS 初始化开始...
配置文件路径: xxx
ABI 目录路径: xxx
BIN 目录路径: xxx
====================================
✅ TransactionProcessor 创建成功！
```

---

### 第三步：启动前端服务

```bash
cd frontend/frontend

# 安装依赖（首次运行需要）
npm install

# 启动开发服务器
npm run dev
```

**访问前端界面**：

打开浏览器访问 `http://localhost:5173`

---

## 💡 核心功能详解

### 1️⃣ 智能合约（链上存证核心）

**文件位置**：[TradeOrderSystem.sol](backend/src/main/resources/contract/TradeOrderSystem.sol)

**合约功能**：

| 功能 | 方法 | 权限要求 | 说明 |
|------|------|---------|------|
| 创建订单 | `createOrder()` | 仅注册卖方 | 在链上创建订单存证 |
| 更新状态 | `updateStatus()` | 操作员/Owner | 推进订单到下一状态 |
| 更新单证哈希 | `updateDocHash()` | 操作员/Owner | 锚定新单证的 IPFS/SHA-256 哈希 |
| 查询订单 | `getOrder()` | 公开 | 查询链上订单完整信息 |
| 角色注册 | `registerSeller/Buyer/Operator()` | 仅 Owner | 注册参与角色 |

**订单状态枚举**：

```solidity
enum OrderStatus {
    Created,        // 0 已创建
    Confirmed,      // 1 双方已确认
    Shipped,        // 2 已发运
    CustomsCleared, // 3 已清关
    Settled,        // 4 已结算
    Disputed        // 5 争议中
}
```

**关键设计原则**：
- ❌ 不涉及任何数字资产转移（仅存证）
- ✅ 所有资金结算由链下银行系统完成
- ✅ 通过事件（Event）记录所有状态变更
- ✅ 支持单证哈希锚定（防篡改证明）

---

### 2️⃣ 后端 API 接口

**基础路径**：`http://localhost:8081/api`

#### 订单相关接口

| 方法 | 路径 | 功能 | 参数 | 返回示例 |
|------|------|------|------|---------|
| **GET** | `/orders` | 获取订单列表 | `?status=0`（可选筛选）| 订单数组 |
| **POST** | `/orders` | 创建新订单 | JSON Body | 新订单对象 |
| **GET** | `/orders/{id}` | 获取订单详情 | 路径参数 `id` | 订单对象 |
| **PUT** | `/orders/{id}/status` | 更新订单状态 | `?status=1` | 成功/失败提示 |

#### 创建订单请求格式

```json
{
  "buyerName": "广州进口贸易有限公司",
  "sellerName": "挪威海产出口集团",
  "goodsDesc": "冷冻三文鱼 200 箱",
  "amount": 1500000,
  "docHash": "QmDocHash001",
  "remark": "测试订单"
}
```

**字段说明**：

| 字段 | 类型 | 必填 | 说明 |
|------|------|------|------|
| `buyerName` | String | ✅ | 买方企业名称 |
| `sellerName` | String | ✅ | 卖方企业名称 |
| `goodsDesc` | String | ✅ | 货物描述 |
| `amount` | Long | ✅ | 结算金额（单位：分）|
| `docHash` | String | ❌ | 单证哈希（IPFS CID 或 SHA-256）|
| `remark` | String | ❌ | 备注信息 |

#### 示例调用

**创建订单**：
```bash
curl -X POST http://localhost:8081/api/orders \
  -H "Content-Type: application/json" \
  -d '{
    "buyerName": "测试买家公司",
    "sellerName": "测试卖家公司",
    "goodsDesc": "电子产品 100 件",
    "amount": 500000,
    "remark": "示例订单"
  }'
```

**获取订单列表**：
```bash
curl http://localhost:8081/api/orders
```

**按状态筛选**：
```bash
curl "http://localhost:8081/api/orders?status=0"
```

**更新订单状态**：
```bash
curl -X PUT "http://localhost:8081/api/orders/1/status?status=1"
```

---

### 3️⃣ 前端功能模块

#### 页面路由

| 路径 | 页面 | 功能描述 |
|------|------|---------|
| `/` | 订单列表 | 展示所有订单，支持状态筛选 |
| `/create` | 创建订单 | 表单填写，提交新订单 |
| `/order/:id` | 订单详情 | 查看订单完整信息和状态 |

#### 主要特性

- ✅ **响应式布局**：基于 Element Plus 组件库
- ✅ **状态标签可视化**：不同颜色区分订单状态
- ✅ **表单校验**：必填项验证
- ✅ **错误处理**：友好的错误提示（ElMessage）
- ✅ **加载状态**：表格 loading 动画

---

## 🔧 核心代码解析

### BlockchainService（区块链交互核心）

**文件位置**：[BlockchainService.java](backend/src/main/java/com/trade/blockchain/BlockchainService.java)

**关键方法**：

#### 1. 初始化方法 `init()`

```java
@PostConstruct
public void init() throws Exception {
    // 解析配置文件路径（支持 classpath: 和绝对路径）
    String resolvedConfigPath = resolveAndExtractConfig(configFile);
    
    // 构建 FISCO SDK 客户端
    bcosSDK = BcosSDK.build(resolvedConfigPath);
    client  = bcosSDK.getClient(groupId);
    keyPair = client.getCryptoSuite().getCryptoKeyPair();
    
    // 创建交易处理器（用于调用智能合约）
    txProcessor = TransactionProcessorFactory
            .createAssembleTransactionProcessor(client, keyPair, abiDirPath, binDirPath);
}
```

**特色功能**：
- ✅ 自动处理 `classpath:` 资源路径（解决 JAR 包运行问题）
- ✅ 将资源提取到临时目录（兼容 IDE 和生产环境）
- ✅ JVM 退出时自动清理临时文件

#### 2. 链上创建订单

```java
public TradeOrder createOrderOnChain(TradeOrder order) throws Exception {
    // 组装合约参数
    List<Object> params = Arrays.asList(
        order.getBuyerName(),
        order.getSellerName(),
        order.getGoodsDesc(),
        BigInteger.valueOf(order.getAmount()),  // 金额转为 BigInteger
        order.getDocHash() != null ? order.getDocHash() : ""
    );
    
    // 发送交易并获取响应
    TransactionResponse response = txProcessor
            .sendTransactionAndGetResponse(
                contractAddress, 
                abiDirPath + "TradeOrderSystem.abi", 
                "createOrder", 
                params
            );
    
    // 提取交易哈希和链上订单 ID
    String txHash = response.getTransactionReceipt().getTransactionHash();
    BigInteger chainId = (BigInteger) response.getReturnObject().get(0);
    
    // 回写至订单对象
    order.setTxHash(txHash);
    order.setChainOrderId(chainId.longValue());
    
    return order;
}
```

#### 3. 链上更新状态

```java
public String updateStatusOnChain(Long chainOrderId, Integer status) throws Exception {
    if (chainOrderId == null || chainOrderId <= 0) return null;
    
    List<Object> params = Arrays.asList(
        BigInteger.valueOf(chainOrderId),
        BigInteger.valueOf(status)
    );
    
    TransactionResponse response = txProcessor
            .sendTransactionAndGetResponse(contractAddress, 
                abiDirPath + "TradeOrderSystem.abi", 
                "updateStatus", 
                params);
                
    return response.getTransactionReceipt().getTransactionHash();
}
```

---

### OrderServiceImpl（业务逻辑层）

**文件位置**：[OrderServiceImpl.java](backend/src/main/java/com/trade/service/impl/OrderServiceImpl.java)

**核心逻辑 — 创建订单（带链上存证）**：

```java
@Override
@Transactional
public TradeOrder createOrder(CreateOrderRequest request) {
    // 1. 构建订单实体
    TradeOrder order = new TradeOrder();
    order.setBuyerName(request.getBuyerName());
    order.setSellerName(request.getSellerName());
    // ... 其他字段赋值
    
    // 2. 保存到数据库（生成自增 ID）
    this.save(order);
    
    // 3. 尝试上链存证（优雅降级）
    try {
        blockchainService.createOrderOnChain(order);
        // 更新链上返回的 txHash 和 chainOrderId
        this.updateById(order);
    } catch (Exception e) {
        log.error("区块链上链失败，订单已保存至数据库", e);
        // 即使区块链失败，不影响主业务流程
    }
    
    return order;
}
```

**降级策略**：
- ✅ 先保存数据库（确保数据不丢失）
- ✅ 再尝试上链（增强数据可信度）
- ✅ 上链失败时记录日志但不抛异常（保证可用性）

---

## 🎨 数据模型

### trade_order 表（订单主表）

| 字段名 | 类型 | 说明 |
|--------|------|------|
| `id` | BIGINT | 主键（自增）|
| `order_no` | VARCHAR(32) | 业务订单号（TO + 时间戳）|
| `buyer_name` | VARCHAR(128) | 买方企业名称 |
| `seller_name` | VARCHAR(128) | 卖方企业名称 |
| `goods_desc` | VARCHAR(512) | 货物描述 |
| `amount` | BIGINT | 结算金额（单位：分）|
| `status` | TINYINT | 订单状态（0-5）|
| `doc_hash` | VARCHAR(256) | 单证哈希（IPFS/SHA-256）|
| `chain_order_id` | BIGINT | 链上订单 ID（合约返回值）|
| `tx_hash` | VARCHAR(128) | 上链交易哈希 |
| `creator_addr` | VARCHAR(64) | 创建者链上地址 |
| `remark` | VARCHAR(512) | 备注 |
| `create_time` | DATETIME | 创建时间 |
| `update_time` | DATETIME | 更新时间 |
| `is_deleted` | TINYINT | 逻辑删除标记（0=正常 1=已删除）|

### 状态码映射

| status值 | 含义 | 前端标签颜色 |
|----------|------|------------|
| 0 | 已创建 | info（灰色）|
| 1 | 已确认 | （默认蓝色）|
| 2 | 已发运 | warning（橙色）|
| 3 | 已清关 | success（绿色）|
| 4 | 已结算 | success（绿色）|
| 5 | 争议中 | danger（红色）|

---

## ⚙️ 配置说明

### 后端配置（application.yml）

**文件位置**：[application.yml](backend/src/main/resources/application.yml)

```yaml
server:
  port: 8081                    # 服务端口

spring:
  datasource:
    url: jdbc:mysql://127.0.0.1:3306/trade_system?useUnicode=true&characterEncoding=UTF-8&serverTimezone=Asia/Shanghai
    username: root              # 数据库用户名
    password: 123456            # 数据库密码
    driver-class-name: com.mysql.cj.jdbc.Driver
    druid:
      initial-size: 5           # 初始连接数
      min-idle: 5               # 最小空闲连接
      max-active: 20            # 最大活跃连接

mybatis-plus:
  mapper-locations: classpath:mapper/*.xml
  global-config:
    db-config:
      logic-delete-field: isDeleted    # 逻辑删除字段
      logic-delete-value: 1            # 已删除值
      logic-not-delete-value: 0        # 未删除值

fisco:
  bcos:
    config-file: classpath:fisco-config.toml   # FISCO SDK 配置文件
    group-id: 1                                # 群组 ID
    contract-address: "0x02460dc5471b0fdc9b06064f848d29d067c91c93"  # 合约地址
```

### FISCO BCOS 配置（fisco-config.toml）

**文件位置**：[fisco-config.toml](backend/src/main/resources/fisco-config.toml)

配置内容包括：
- 节点地址（如 `192.168.101.132:20200`）
- 证书路径（`conf/ca.crt`, `conf/sdk.crt`, `conf/sdk.key`）
- 加密类型和国密开关等

### 前端代理配置（vite.config.js）

**文件位置**：[vite.config.js](frontend/frontend/vite.config.js)

```javascript
server: {
  port: 5173,
  proxy: {
    '/api': {
      target: 'http://localhost:8081',  // 转发到后端
      changeOrigin: true                // 修改 Origin 头
    }
  }
}
```

---

## 🛠️ 开发指南

### 常用命令

#### 后端（Maven）

```bash
# 编译项目
mvn clean compile

# 运行测试
mvn test

# 打包（跳过测试）
mvn clean package -DskipTests

# 运行应用
mvn spring-boot:run

# 清理构建产物
mvn clean
```

#### 前端（NPM）

```bash
# 安装依赖
npm install

# 启动开发服务器
npm run dev

# 生产环境构建
npm run build

# 预览构建结果
npm run preview
```

---

### 代码规范建议

1. **Java 后端**
   - 遵循阿里巴巴 Java 开发手册
   - 使用 Lombok 减少样板代码（`@Data`, `@TableName` 等）
   - Controller 层只做参数校验和调用 Service
   - Service 层处理业务逻辑和事务管理
   - 异常要捕获并返回友好的错误信息

2. **Vue 前端**
   - 使用 Composition API (`<script setup>`)
   - 组件命名采用 PascalCase
   - API 调用统一封装在 `src/api/` 目录
   - 使用 Element Plus 组件保持 UI 一致性

3. **智能合约**
   - 遵循 Solidity 最佳实践
   - 状态变量使用 `private` + public getter
   - 关键操作必须发射事件（Event）
   - 添加详细的 NatSpec 注释

---

## 🧪 测试说明

### 手动测试步骤

1. **启动全部服务**
   ```bash
   # 终端 1：启动后端
   cd backend && mvn spring-boot:run
   
   # 终端 2：启动前端
   cd frontend/frontend && npm run dev
   ```

2. **访问前端界面**
   - 打开浏览器访问 `http://localhost:5173`
   - 应看到订单列表页面（可能有预置的测试数据）

3. **测试创建订单**
   - 点击"创建订单"按钮
   - 填写表单（买方、卖方、货物描述、金额）
   - 提交后检查是否在列表中出现

4. **测试订单详情**
   - 点击某条订单的"详情"按钮
   - 查看完整的订单信息展示

5. **验证链上存证**（可选）
   - 如果 FISCO BCOS 节点可用
   - 检查新建订单是否包含 `txHash` 和 `chainOrderId`
   - 可通过区块链浏览器查询交易确认情况

---

## 🐛 故障排查

### 常见问题及解决方案

#### Q1: 后端启动报错 `FileNotFoundException: classpath:fisco-config.toml`

**原因**：FISCO SDK 不支持 Spring 的 `classpath:` 协议前缀

**解决方案**：
- ✅ 项目已通过 [BlockchainService.resolveAndExtractConfig()](backend/src/main/java/com/trade/blockchain/BlockchainService.java) 解决此问题
- 该方法会自动将资源提取到临时目录

**验证**：检查启动日志是否显示：
```
✅ 已提取资源目录: conf/ -> ... (3 个文件)
✅ 已提取资源目录: abi/ -> ... (2 个文件)
✅ TransactionProcessor 创建成功！
```

---

#### Q2: 前端请求返回 500 错误

**可能原因**：
1. 后端服务未启动
2. Vite 代理配置错误（端口或路径重写问题）
3. 数据库未初始化或连接失败

**排查步骤**：
```bash
# 1. 确认后端运行正常
curl http://localhost:8081/api/orders

# 2. 检查 Vite 代理配置
# 确保 vite.config.js 中 target 为 http://localhost:8081
# 且没有 pathRewrite 删除 /api 前缀

# 3. 检查数据库连接
mysql -u root -p123456 -e "USE trade_system; SHOW TABLES;"
```

---

#### Q3: 数据库连接失败 `Communications link failure`

**解决方案**：
1. 确认 MySQL 服务已启动
2. 检查 `application.yml` 中的数据库连接参数
3. 确认已执行 `init.sql` 初始化脚本
4. 检查防火墙是否放行 3306 端口

---

#### Q4: 区块链上链失败但订单仍保存成功

**这是预期行为！**

系统采用**优雅降级策略**：
- ✅ 订单优先保存到数据库（保证数据不丢失）
- ✅ 再尝试上链存证（增强可信度）
- ✅ 即使区块链不可用，核心业务仍正常运行
- ✅ 上链失败会记录错误日志，不会影响用户体验

**如果需要强制上链**：
1. 检查 FISCO BCOS 节点是否可达（`192.168.101.132:20200`）
2. 确认合约地址配置正确
3. 检查证书文件是否完整（`conf/` 目录下应有 3 个文件）
4. 查看 `[BlockchainService]` 相关的错误日志

---

#### Q5: 端口被占用

**解决方案**：
```bash
# Windows 查找占用端口的进程
netstat -ano | findstr :8081

# 结束进程（替换 PID）
taskkill /PID <进程ID> /F

# 或者修改 application.yml 中的 server.port 为其他端口
```

---

## 📈 性能优化建议

### 数据库层面

1. **添加索引优化查询**
   ```sql
   -- 已有索引
   ALTER TABLE trade_order ADD INDEX idx_status (status);
   ALTER TABLE trade_order ADD INDEX idx_create_time (create_time);
   
   -- 可考虑新增
   ALTER TABLE trade_order ADD INDEX idx_buyer_seller (buyer_name, seller_name);
   ```

2. **使用 Druid 连接池监控**
   - 访问 `http://localhost:8081/druid/index.html` 查看 SQL 监控
   - 分析慢查询并优化

3. **读写分离**（大规模场景）
   - 主库处理写入
   - 从库处理查询

### 应用层面

1. **添加 Redis 缓存**
   - 缓存热点订单数据
   - 减少数据库压力

2. **接口限流**
   - 使用 Sentinel 或 Guava RateLimiter
   - 防止恶意请求

3. **异步处理**
   - 链上存证改为异步任务（消息队列）
   - 提升接口响应速度

### 前端层面

1. **代码分割和懒加载**
   ```javascript
   // 路由懒加载
   const OrderDetail = () => import('./views/OrderDetail.vue')
   ```

2. **虚拟滚动**（大量数据时）
   - 使用 Element Plus 的 `table-v2` 组件

3. **CDN 加速**
   - 将静态资源上传至 CDN

---

## 🔒 安全注意事项

### 当前安全措施

- ✅ **SQL 注入防护**：使用 MyBatis-Plus 参数化查询
- ✅ **XSS 防护**：Vue 自动转义输出
- ✅ **CORS 配置**：后端已开启跨域支持（`@CrossOrigin(origins = "*")`）

### 待加强项（生产环境必须）

⚠️ **以下功能当前未实现，生产部署前需补充**：

1. **身份认证与授权**
   - 实现 JWT Token 或 OAuth2
   - 添加登录/注册功能
   - 基于角色的访问控制（RBAC）

2. **接口加密**
   - 启用 HTTPS
   - 敏感字段加密存储（如金额、企业名称）

3. **输入校验增强**
   - 使用 `@Validated` + JSR 303 注解
   - 限制字符串长度
   - 防止 XSS 攻击（虽然 Vue 有基本防护）

4. **审计日志**
   - 记录所有敏感操作
   - 包含操作人、时间、IP、内容

5. **速率限制**
   - 防止暴力破解
   - 防止 DDoS 攻击

---

## 📚 相关文档索引

| 文档 | 路径 | 内容 |
|------|------|------|
| **本说明文档** | `README.md` | 项目总体介绍和使用指南 |
| **FISCO BCOS 修复记录** | `backend/src/main/resources/FISCO_BCOS_修复记录.md` | SDK 路径问题详细修复过程 |
| **前端修改记录** | `frontend/frontend/src/修改记录.md` | 前后端连接调试记录 |
| **智能合约源码** | `backend/src/main/resources/contract/TradeOrderSystem.sol` | 链上订单存证合约 |
| **数据库初始化脚本** | `backend/src/main/resources/sql/init.sql` | 建表语句和测试数据 |
| **Spring Boot 配置** | `backend/src/main/resources/application.yml` | 后端服务配置 |
| **Vite 配置** | `frontend/frontend/vite.config.js` | 前端构建和代理配置 |

---

## 🤝 贡献指南

### 开发流程

1. Fork 本仓库
2. 创建功能分支 (`git checkout -b feature/AmazingFeature`)
3. 提交更改 (`git commit -m 'Add some AmazingFeature'`)
4. 推送到分支 (`git push origin feature/AmazingFeature`)
5. 开启 Pull Request

### 代码风格

- **Java**: 遵循 Google Java Style Guide
- **Vue**: 遵循 Vue 官方风格指南
- **Solidity**: 遵循 Solidity Style Guide
- **注释**: 重要逻辑必须添加中文注释

### 提交信息规范

```
<type>(<scope>): <subject>

<body>

<footer>
```

**type 类型**：
- `feat`: 新功能
- `fix`: 修复 bug
- `docs`: 文档更新
- `style`: 代码格式调整
- `refactor`: 重构
- `test`: 测试相关
- `chore`: 构建/工具变动

---

## 📜 许可证

本项目仅供学习和研究使用。

---

## 📞 联系方式

如有问题或建议，欢迎通过以下方式联系：

- 提交 Issue
- 发起 Discussion

---

## 🙏 致谢

感谢以下开源项目：

- [Spring Boot](https://spring.io/projects/spring-boot) — 企业级 Java 应用框架
- [MyBatis-Plus](https://baomidou.com/) — 强大的 MyBatis 增强工具
- [Vue.js](https://vuejs.org/) — 渐进式 JavaScript 框架
- [Element Plus](https://element-plus.org/) — 基于 Vue 3 的组件库
- [FISCO BCOS](https://fisco-bcos.org/) — 国产金融级联盟链
- [Vite](https://vitejs.dev/) — 下一代前端构建工具

---

## 📊 项目统计

| 指标 | 数量 |
|------|------|
| 后端 Java 文件 | 10 个 |
| 前端 Vue 组件 | 4 个 |
| 智能合约 | 1 个 |
| 数据库表 | 3 个 |
| REST API 接口 | 4 个 |
| 前端页面 | 3 个 |
| 代码总行数 | ~1500 行（估算）|

---

## 🎯 版本历史

### v1.0.0 (2026-05-12)

**初始版本发布**：

✅ **已完成功能**：
- [x] 贸易订单 CRUD（创建、读取、更新状态）
- [x] 链上存证集成（FISCO BCOS 智能合约交互）
- [x] 前后端分离架构（Vue 3 + Spring Boot）
- [x] 数据库设计与初始化脚本
- [x] 优雅降级机制（区块链不可用时仍可运行）
- [x] 完整的项目文档

🔧 **关键技术突破**：
- 解决了 FISCO BCOS SDK 在 Spring Boot 中的资源加载问题
- 实现了 classpath: 协议到临时目录的自动转换
- 兼容 IDE 开发环境和 JAR 包生产部署

📋 **已知限制**：
- [ ] 未实现用户认证授权系统
- [ ] 未实现单证文件上传功能
- [ ] 未实现订单审批工作流
- [ ] 缺少单元测试和集成测试
- [ ] 前端缺少分页功能的完整实现

🚀 **下一步计划**：
- [ ] 添加 JWT 身份认证
- [ ] 实现文件上传（IPFS 集成）
- [ ] 添加单元测试（JUnit 5 + Mockito）
- [ ] Docker 容器化部署
- [ ] 接入真实区块链测试网络
- [ ] 完善前端分页和搜索功能
- [ ] 添加操作日志和审计功能

---

## 🌟 核心亮点总结

### 1. 区块链融合创新

本项目成功将**传统贸易订单管理系统**与**联盟链技术**结合：

- **存证而非转账**：巧妙地利用区块链的不可篡改性进行数据存证，避免了复杂的资产建模
- **状态机设计**：清晰的 6 种订单状态流转，符合实际贸易场景
- **事件驱动**：智能合约通过 Event 记录所有关键操作，便于后续审计和追溯

### 2. 工程化实践

- **优雅降级**：区块链层故障不影响核心业务，保证了系统的高可用性
- **资源管理**：解决了 SDK 在 Spring Boot 环境下的路径兼容性问题
- **分层架构**：标准的 Controller → Service → DAO 三层架构，职责清晰
- **配置灵活**：支持多种配置方式（classpath、相对路径、绝对路径）

### 3. 前后端协作

- **统一响应格式**：`ApiResult<T>` 封装，便于前端处理
- **RESTful 设计**：符合业界标准的 API 设计
- **代理开发**：Vite 开发服务器代理解决了跨域问题
- **组件化开发**：基于 Vue 3 Composition API，代码复用性强

---

**🎉 感谢使用本项目！如有任何问题，欢迎提 Issue 反馈。**

---

*最后更新时间：2026-05-12*  
*文档维护者：AI Assistant*
