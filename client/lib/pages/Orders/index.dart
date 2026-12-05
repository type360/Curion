import 'package:flutter/material.dart';

import '../../api/trade_api.dart';
import '../../components/app_refresh.dart';
import '../../components/cards.dart';
import '../../components/ui.dart';
import '../../theme/app_theme.dart';
import '../../utils/Formatters.dart';
import '../../utils/ToastUtils.dart';
import '../../viewmodels/models.dart';

class OrdersPage extends StatefulWidget {
  const OrdersPage({super.key});

  @override
  State<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends State<OrdersPage> {
  final List<(String, String?)> _tabs = const [
    ('全部', null),
    ('待支付', 'CONFIRM'),
    ('已支付', 'PAID'),
    ('已完成', 'FINISH'),
    ('已关闭', 'CLOSED'),
  ];

  List<TradeOrderItem> _orders = [];
  bool _loading = true;
  int _tabIndex = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (mounted) setState(() => _loading = true);
    try {
      final result = await tradeApi.orderList(pageSize: 50);
      if (!mounted) return;
      setState(() => _orders = result.list);
    } catch (e) {
      if (mounted) ToastUtils.showError(e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  List<TradeOrderItem> get _filtered {
    final state = _tabs[_tabIndex].$2;
    if (state == null) return _orders;
    return _orders.where((e) => e.orderState == state).toList();
  }

  Future<void> _pay(TradeOrderItem order) async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => Container(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
        decoration: const BoxDecoration(
          color: AppColors.backgroundAlt,
          borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('支付订单', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 6),
            Text('订单号 ${order.orderId}', style: const TextStyle(fontSize: 11.5, color: AppColors.textMuted)),
            const SizedBox(height: 16),
            Row(
              children: [
                const Text('应付金额', style: TextStyle(fontSize: 13, color: AppColors.textMuted)),
                const Spacer(),
                PriceText(order.orderAmount, fontSize: 26),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.accent.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.accent.withValues(alpha: 0.3)),
              ),
              child: const Row(
                children: [
                  Icon(Icons.bolt_rounded, color: AppColors.accent, size: 20),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      '模拟支付：提交后约 3 秒自动完成支付',
                      style: TextStyle(fontSize: 11.5, color: AppColors.textMuted),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            GradientButton(
              text: '确认支付',
              onPressed: () {
                Navigator.pop(sheetContext);
                _doPay(order);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _doPay(TradeOrderItem order) async {
    LoadingDialog.show('支付确认中...');
    try {
      await tradeApi.pay(order.orderId, payChannel: 'MOCK');
      await tradeApi.waitForPaid(order.orderId);
      LoadingDialog.hide();
      if (!mounted) return;
      await _showSuccess('支付成功', '订单 ${order.orderId} 已完成支付');
      _load();
    } catch (e) {
      LoadingDialog.hide();
      if (!mounted) return;
      ToastUtils.showError(e.toString());
      _load();
    }
  }

  Future<void> _cancel(TradeOrderItem order) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surfaceHigh,
        title: const Text('取消订单', style: TextStyle(fontSize: 16)),
        content: const Text('确定要取消该订单吗？取消后不可恢复。', style: TextStyle(fontSize: 13)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('再想想')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('确认取消', style: TextStyle(color: AppColors.danger)),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await tradeApi.cancel(order.orderId);
      ToastUtils.showSuccess('订单已取消');
      _load();
    } catch (e) {
      ToastUtils.showError(e.toString());
    }
  }

  Future<void> _showSuccess(String title, String content) {
    return showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surfaceHigh,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: AppColors.success.withValues(alpha: 0.14),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check_rounded, color: AppColors.success, size: 32),
            ),
            const SizedBox(height: 14),
            Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            Text(
              content,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 11.5, color: AppColors.textMuted),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('知道了')),
        ],
      ),
    );
  }

  void _showDetail(TradeOrderItem order) {
    showAppSheet(
      context,
      SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Text('订单详情', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                const Spacer(),
                StateChip.order(order.orderState),
              ],
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                CoverImage(
                  url: order.goodsPicUrl,
                  width: 70,
                  height: 70,
                  fallbackText: order.goodsName,
                  radius: BorderRadius.circular(14),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(order.goodsName, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 6),
                      Text(
                        '${Formatters.money(order.itemPrice)} × ${order.itemCount}',
                        style: const TextStyle(fontSize: 11.5, color: AppColors.textMuted),
                      ),
                    ],
                  ),
                ),
                PriceText(order.orderAmount, fontSize: 20),
              ],
            ),
            const Divider(height: 30),
            KeyValueRow('订单编号', order.orderId),
            KeyValueRow('订单状态', order.stateLabel),
            KeyValueRow('商品类型', '数字藏品'),
            KeyValueRow('支付方式', order.payChannel.isEmpty ? '--' : order.payChannel),
            KeyValueRow('下单时间', Formatters.dateTime(order.orderConfirmedTime)),
            KeyValueRow('支付时间', Formatters.dateTime(order.paySucceedTime)),
            KeyValueRow('积分抵扣', order.usedPoints > 0 ? '${order.usedPoints} 积分' : '未使用'),
            KeyValueRow('实付金额', Formatters.money(order.orderAmount), valueColor: AppColors.gold),
            const SizedBox(height: 18),
            if (order.canPay)
              Row(
                children: [
                  Expanded(child: GhostButton(text: '取消订单', onPressed: () {
                    Navigator.pop(context);
                    _cancel(order);
                  })),
                  const SizedBox(width: 12),
                  Expanded(
                    child: GradientButton(text: '去支付', onPressed: () {
                      Navigator.pop(context);
                      _pay(order);
                    }),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(18, 14, 18, 4),
              child: Text(
                '我的订单',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, letterSpacing: 0.4),
              ),
            ),
            SizedBox(
              height: 50,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(18, 10, 18, 4),
                itemCount: _tabs.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final selected = index == _tabIndex;
                  return GestureDetector(
                    onTap: () => setState(() => _tabIndex = index),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 9),
                      decoration: BoxDecoration(
                        gradient: selected ? AppColors.brandGradient : null,
                        color: selected ? null : Colors.white.withValues(alpha: 0.05),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: selected ? Colors.transparent : Colors.white.withValues(alpha: 0.08),
                        ),
                      ),
                      child: Text(
                        _tabs[index].$1,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
                          color: selected ? Colors.white : AppColors.textMuted,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator(color: AppColors.accent))
                  : AppRefresh(
                      onRefresh: _load,
                      slivers: [
                        if (_filtered.isEmpty)
                          const SliverFillRemaining(
                            hasScrollBody: false,
                            child: EmptyState(text: '暂无相关订单', icon: Icons.receipt_long_outlined),
                          )
                        else
                          SliverPadding(
                            padding: const EdgeInsets.fromLTRB(18, 10, 18, 24),
                            sliver: SliverList.separated(
                              itemCount: _filtered.length,
                              separatorBuilder: (_, __) => const SizedBox(height: 12),
                              itemBuilder: (context, index) {
                                final order = _filtered[index];
                                return OrderCard(
                                  order: order,
                                  onTap: () => _showDetail(order),
                                  onPay: () => _pay(order),
                                  onCancel: () => _cancel(order),
                                );
                              },
                            ),
                          ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
