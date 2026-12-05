-- 积分抵扣订单金额字段迁移脚本
-- 说明：100 积分抵扣 1 元；order_amount 保存抵扣后的实际支付金额。
-- 当前项目 DDL 使用 trade_order_0000 ~ trade_order_0003 作为真实分片表，
-- 如果你的环境额外保留了非分片 trade_order 表，也需要追加同样 3 个字段。

ALTER TABLE `trade_order_0000`
    ADD COLUMN `original_order_amount` decimal(18, 6) DEFAULT NULL COMMENT '抵扣前订单原始金额' AFTER `order_amount`,
    ADD COLUMN `point_deduction_amount` decimal(18, 6) DEFAULT NULL COMMENT '积分抵扣金额' AFTER `original_order_amount`,
    ADD COLUMN `used_points` int DEFAULT 0 COMMENT '使用积分数' AFTER `point_deduction_amount`;

ALTER TABLE `trade_order_0001`
    ADD COLUMN `original_order_amount` decimal(18, 6) DEFAULT NULL COMMENT '抵扣前订单原始金额' AFTER `order_amount`,
    ADD COLUMN `point_deduction_amount` decimal(18, 6) DEFAULT NULL COMMENT '积分抵扣金额' AFTER `original_order_amount`,
    ADD COLUMN `used_points` int DEFAULT 0 COMMENT '使用积分数' AFTER `point_deduction_amount`;

ALTER TABLE `trade_order_0002`
    ADD COLUMN `original_order_amount` decimal(18, 6) DEFAULT NULL COMMENT '抵扣前订单原始金额' AFTER `order_amount`,
    ADD COLUMN `point_deduction_amount` decimal(18, 6) DEFAULT NULL COMMENT '积分抵扣金额' AFTER `original_order_amount`,
    ADD COLUMN `used_points` int DEFAULT 0 COMMENT '使用积分数' AFTER `point_deduction_amount`;

ALTER TABLE `trade_order_0003`
    ADD COLUMN `original_order_amount` decimal(18, 6) DEFAULT NULL COMMENT '抵扣前订单原始金额' AFTER `order_amount`,
    ADD COLUMN `point_deduction_amount` decimal(18, 6) DEFAULT NULL COMMENT '积分抵扣金额' AFTER `original_order_amount`,
    ADD COLUMN `used_points` int DEFAULT 0 COMMENT '使用积分数' AFTER `point_deduction_amount`;

ALTER TABLE `trade_order__test`
    ADD COLUMN `original_order_amount` decimal(18, 6) DEFAULT NULL COMMENT '抵扣前订单原始金额' AFTER `order_amount`,
    ADD COLUMN `point_deduction_amount` decimal(18, 6) DEFAULT NULL COMMENT '积分抵扣金额' AFTER `original_order_amount`,
    ADD COLUMN `used_points` int DEFAULT 0 COMMENT '使用积分数' AFTER `point_deduction_amount`;
