// SPDX-License-Identifier: MIT
pragma solidity ^0.6.10;

/**
 * @title  TradeOrderSystem
 * @notice 数字丝路跨境贸易供应链协同系统 — 链上订单存证合约
 * @dev    运行于 FISCO BCOS 2.11，Solidity ^0.6.10
 *         职责：订单信息上链、状态流转存证、单证哈希锚定
 *         不涉及任何数字资产转移，所有资金结算由链下银行系统完成
 */
contract TradeOrderSystem {

    // ──────────────────────────────────────────────────────────────
    //  枚举：订单状态
    // ──────────────────────────────────────────────────────────────
    enum OrderStatus {
        Created,        // 0 已创建
        Confirmed,      // 1 双方已确认
        Shipped,        // 2 已发运
        CustomsCleared, // 3 已清关
        Settled,        // 4 已结算
        Disputed        // 5 争议中
    }

    // ──────────────────────────────────────────────────────────────
    //  结构体：贸易订单
    // ──────────────────────────────────────────────────────────────
    struct TradeOrder {
        uint256     orderId;
        string      buyerName;
        string      sellerName;
        string      goodsDesc;
        uint256     amount;        // 结算金额（分），链下货币，链上仅存证
        OrderStatus status;
        string      docHash;       // 最新单证 IPFS / SHA-256 哈希
        address     creatorAddr;
        uint256     createTime;
    }

    // ──────────────────────────────────────────────────────────────
    //  状态变量
    // ──────────────────────────────────────────────────────────────
    address private _owner;
    uint256 private _orderCounter;

    mapping(uint256 => TradeOrder)  public orders;
    mapping(address => bool)        public registeredSellers;
    mapping(address => bool)        public registeredBuyers;
    mapping(address => bool)        public registeredOperators;  // 海关 / 物流 / 银行

    // ──────────────────────────────────────────────────────────────
    //  事件
    // ──────────────────────────────────────────────────────────────
    event OrderCreated(
        uint256 indexed orderId,
        address indexed creator,
        string  buyerName,
        string  sellerName,
        uint256 amount
    );
    event StatusUpdated(
        uint256 indexed orderId,
        OrderStatus     oldStatus,
        OrderStatus     newStatus,
        address         operator
    );
    event DocHashUpdated(
        uint256 indexed orderId,
        string          newHash,
        address         operator
    );

    // ──────────────────────────────────────────────────────────────
    //  修饰符
    // ──────────────────────────────────────────────────────────────
    modifier onlyOwner() {
        require(msg.sender == _owner, "TradeOrder: not owner");
        _;
    }
    modifier onlySeller() {
        require(registeredSellers[msg.sender], "TradeOrder: not registered seller");
        _;
    }
    modifier onlyOperator() {
        require(
            registeredOperators[msg.sender] || msg.sender == _owner,
            "TradeOrder: not authorized operator"
        );
        _;
    }
    modifier orderExists(uint256 orderId) {
        require(orders[orderId].orderId != 0, "TradeOrder: order not found");
        _;
    }

    // ──────────────────────────────────────────────────────────────
    //  构造函数
    // ──────────────────────────────────────────────────────────────
    constructor() public {
        _owner = msg.sender;
    }

    // ──────────────────────────────────────────────────────────────
    //  角色管理（仅 Owner）
    // ──────────────────────────────────────────────────────────────
    function registerSeller(address account) external onlyOwner {
        registeredSellers[account] = true;
    }

    function registerBuyer(address account) external onlyOwner {
        registeredBuyers[account] = true;
    }

    function registerOperator(address account) external onlyOwner {
        registeredOperators[account] = true;
    }

    // ──────────────────────────────────────────────────────────────
    //  创建订单（仅注册卖方）
    // ──────────────────────────────────────────────────────────────
    /// @notice 卖方在链上创建贸易订单存证
    /// @param  buyerName  买方企业名称
    /// @param  sellerName 卖方企业名称
    /// @param  goodsDesc  货物描述
    /// @param  amount     结算金额（分）
    /// @param  docHash    初始单证哈希
    /// @return 新订单 ID
    function createOrder(
        string calldata buyerName,
        string calldata sellerName,
        string calldata goodsDesc,
        uint256         amount,
        string calldata docHash
    ) external onlySeller returns (uint256) {
        require(amount > 0, "TradeOrder: amount must be positive");

        _orderCounter += 1;
        uint256 newId = _orderCounter;

        orders[newId] = TradeOrder({
            orderId:     newId,
            buyerName:   buyerName,
            sellerName:  sellerName,
            goodsDesc:   goodsDesc,
            amount:      amount,
            status:      OrderStatus.Created,
            docHash:     docHash,
            creatorAddr: msg.sender,
            createTime:  now
        });

        emit OrderCreated(newId, msg.sender, buyerName, sellerName, amount);
        return newId;
    }

    // ──────────────────────────────────────────────────────────────
    //  更新订单状态（授权操作员）
    // ──────────────────────────────────────────────────────────────
    /// @notice 将指定订单推进到新状态
    function updateStatus(uint256 orderId, OrderStatus newStatus)
        external
        onlyOperator
        orderExists(orderId)
    {
        OrderStatus old = orders[orderId].status;
        require(old != OrderStatus.Settled,  "TradeOrder: already settled");
        require(old != newStatus,            "TradeOrder: status unchanged");
        orders[orderId].status = newStatus;
        emit StatusUpdated(orderId, old, newStatus, msg.sender);
    }

    // ──────────────────────────────────────────────────────────────
    //  更新单证哈希（授权操作员）
    // ──────────────────────────────────────────────────────────────
    /// @notice 上传新单证后，将 IPFS/SHA-256 哈希锚定到链上
    function updateDocHash(uint256 orderId, string calldata newHash)
        external
        onlyOperator
        orderExists(orderId)
    {
        orders[orderId].docHash = newHash;
        emit DocHashUpdated(orderId, newHash, msg.sender);
    }

    // ──────────────────────────────────────────────────────────────
    //  查询
    // ──────────────────────────────────────────────────────────────
    function getOrder(uint256 orderId)
        external
        view
        orderExists(orderId)
        returns (
            uint256 id,
            string  memory buyerName,
            string  memory sellerName,
            string  memory goodsDesc,
            uint256 amount,
            uint8   status,
            string  memory docHash,
            address creator,
            uint256 createTime
        )
    {
        TradeOrder storage o = orders[orderId];
        return (
            o.orderId, o.buyerName, o.sellerName, o.goodsDesc,
            o.amount, uint8(o.status), o.docHash, o.creatorAddr, o.createTime
        );
    }

    function getOrderCount() external view returns (uint256) {
        return _orderCounter;
    }

    function owner() external view returns (address) { return _owner; }
}
