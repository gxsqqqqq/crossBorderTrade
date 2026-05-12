-- 数字丝路跨境贸易供应链协同系统 - 数据库初始化脚本
-- 数据库: trade_system

CREATE DATABASE IF NOT EXISTS trade_system DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;
USE trade_system;

-- 订单表
DROP TABLE IF EXISTS `trade_order`;
CREATE TABLE `trade_order` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `order_no` varchar(32) NOT NULL COMMENT '订单编号',
  `buyer_name` varchar(100) NOT NULL COMMENT '买方名称',
  `seller_name` varchar(100) NOT NULL COMMENT '卖方名称',
  `goods_desc` varchar(500) NOT NULL COMMENT '商品描述',
  `amount` bigint NOT NULL COMMENT '订单金额（分）',
  `status` int NOT NULL DEFAULT '0' COMMENT '订单状态: 0-待确认, 1-已确认, 2-已完成, 3-已取消',
  `doc_hash` varchar(128) DEFAULT NULL COMMENT '文档哈希',
  `chain_order_id` bigint DEFAULT NULL COMMENT '链上订单ID',
  `tx_hash` varchar(128) DEFAULT NULL COMMENT '交易哈希',
  `creator_addr` varchar(64) DEFAULT NULL COMMENT '创建者地址',
  `remark` varchar(500) DEFAULT NULL COMMENT '备注',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `is_deleted` int NOT NULL DEFAULT '0' COMMENT '逻辑删除: 0-未删除, 1-已删除',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_order_no` (`order_no`),
  KEY `idx_buyer_name` (`buyer_name`),
  KEY `idx_seller_name` (`seller_name`),
  KEY `idx_status` (`status`),
  KEY `idx_create_time` (`create_time`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='贸易订单表';

-- 插入测试数据
INSERT INTO `trade_order` (`order_no`, `buyer_name`, `seller_name`, `goods_desc`, `amount`, `status`, `doc_hash`, `remark`) VALUES
('TO20260511000101', '阿里巴巴国际', '华为技术有限公司', '智能手机配件 1000件', 5000000, 1, 'QmTest123', '首批样品订单'),
('TO20260511000202', '京东商城', '小米科技', '智能手表 500块', 2500000, 0, NULL, '等待确认'),
('TO20260511000303', '亚马逊中国', '比亚迪股份', '电动汽车电池组 50套', 15000000, 2, 'QmTxHash456', '已完成交付');