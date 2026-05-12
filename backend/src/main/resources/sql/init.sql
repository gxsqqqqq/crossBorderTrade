-- ============================================================
-- 数字丝路跨境贸易供应链协同系统 — 数据库初始化脚本
-- 数据库：MySQL 8.0+
-- ============================================================

CREATE DATABASE IF NOT EXISTS trade_system
    DEFAULT CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE trade_system;

-- ------------------------------------------------------------
-- 贸易订单表
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS trade_order (
    id              BIGINT          NOT NULL AUTO_INCREMENT   COMMENT '主键',
    order_no        VARCHAR(32)     NOT NULL                  COMMENT '业务订单号（前缀 TO + 时间戳）',
    buyer_name      VARCHAR(128)    NOT NULL                  COMMENT '买方企业名称',
    seller_name     VARCHAR(128)    NOT NULL                  COMMENT '卖方企业名称',
    goods_desc      VARCHAR(512)    NOT NULL                  COMMENT '货物描述',
    amount          BIGINT          NOT NULL DEFAULT 0        COMMENT '结算金额（分）',
    status          TINYINT         NOT NULL DEFAULT 0        COMMENT '状态 0=已创建 1=已确认 2=已发运 3=已清关 4=已结算 5=争议中',
    doc_hash        VARCHAR(256)                              COMMENT '最新单证哈希（IPFS CID 或 SHA-256）',
    chain_order_id  BIGINT                                    COMMENT '链上订单 ID（合约返回值）',
    tx_hash         VARCHAR(128)                              COMMENT '上链交易哈希',
    creator_addr    VARCHAR(64)                               COMMENT '创建者链上地址',
    remark          VARCHAR(512)                              COMMENT '备注',
    create_time     DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    update_time     DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    is_deleted      TINYINT         NOT NULL DEFAULT 0        COMMENT '逻辑删除 0=正常 1=已删除',
    PRIMARY KEY (id),
    UNIQUE KEY uq_order_no (order_no),
    KEY idx_status (status),
    KEY idx_create_time (create_time)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='贸易订单表';

-- ------------------------------------------------------------
-- 单证记录表
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS trade_document (
    id          BIGINT          NOT NULL AUTO_INCREMENT   COMMENT '主键',
    order_id    BIGINT          NOT NULL                  COMMENT '关联订单 ID（trade_order.id）',
    doc_type    TINYINT         NOT NULL                  COMMENT '单证类型 1=提单 2=发票 3=装箱单 4=清关证明 5=其他',
    doc_name    VARCHAR(256)    NOT NULL                  COMMENT '文件名',
    doc_hash    VARCHAR(256)    NOT NULL                  COMMENT '文件哈希',
    ipfs_cid    VARCHAR(128)                              COMMENT 'IPFS CID（可选）',
    uploader    VARCHAR(128)                              COMMENT '上传人',
    tx_hash     VARCHAR(128)                              COMMENT '上链锚定交易哈希',
    create_time DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '上传时间',
    PRIMARY KEY (id),
    KEY idx_order_id (order_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='贸易单证记录表';

-- ------------------------------------------------------------
-- 状态流转日志表
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS order_status_log (
    id          BIGINT          NOT NULL AUTO_INCREMENT   COMMENT '主键',
    order_id    BIGINT          NOT NULL                  COMMENT '关联订单 ID',
    old_status  TINYINT         NOT NULL                  COMMENT '变更前状态',
    new_status  TINYINT         NOT NULL                  COMMENT '变更后状态',
    operator    VARCHAR(128)                              COMMENT '操作人',
    tx_hash     VARCHAR(128)                              COMMENT '链上交易哈希',
    remark      VARCHAR(512)                              COMMENT '变更说明',
    create_time DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '操作时间',
    PRIMARY KEY (id),
    KEY idx_order_id (order_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='订单状态流转日志';

-- ------------------------------------------------------------
-- 测试数据（可选）
-- ------------------------------------------------------------
INSERT INTO trade_order (order_no, buyer_name, seller_name, goods_desc, amount, status, doc_hash, remark)
VALUES
('TO20260304001', '广州进口贸易有限公司', '挪威海产出口集团', '冷冻三文鱼 200 箱', 1500000, 0, 'QmDocHash001', '测试订单1'),
('TO20260304002', '上海丝路贸易公司',   '法国波尔多酒庄',   '红葡萄酒 500 瓶',   980000,  1, 'QmDocHash002', '测试订单2');
