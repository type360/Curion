import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../api/collection_api.dart';
import '../../api/trade_api.dart';
import '../../components/ui.dart';
import '../../theme/app_theme.dart';
import '../../utils/DioRequest.dart';
import '../../utils/Formatters.dart';
import '../../utils/ToastUtils.dart';
import '../../viewmodels/models.dart';
import '../Main/index.dart';
import '../HeldCollections/index.dart';

class CollectionDetailPage extends StatefulWidget {
  final CollectionItem item;

  const CollectionDetailPage({super.key, required this.item});

  @override
  State<CollectionDetailPage> createState() => _CollectionDetailPageState();
}

class _CollectionDetailPageState extends State<CollectionDetailPage> {
  late CollectionItem _item = widget.item;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    try {
      final item = await collectionApi.collectionInfo(widget.item.id);
      if (mounted) setState(() => _item = item);
    } catch (_) {
      // 保留列表页传入的数据
    }
  }

  Future<void> _book() async {
    setState(() => _busy = true);
    try {
      await tradeApi.book(goodsId: _item.id);
      if (!mounted) return;
      ToastUtils.showSuccess('预约成功，开售前会提醒你');
      setState(() => _item = CollectionItem(
            id: _item.id,
            name: _item.name,
            cover: _item.cover,
            price: _item.price,
            quantity: _item.quantity,
            inventory: _item.inventory,
            saleTime: _item.saleTime,
            bookStartTime: _item.bookStartTime,
            bookEndTime: _item.bookEndTime,
            canBook: _item.canBook,
            hasBooked: true,
            state: _item.state,
          ));
    } catch (e) {
      ToastUtils.showError(e.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _showBuySheet() async {
    int count = 1;
    final pointsController = TextEditingController();
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            final points = int.tryParse(pointsController.text) ?? 0;
            final deduction = points / 100;
            final total = (_item.price * count - deduction).clamp(0.01, double.infinity);
            return Container(
              padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(context).viewInsets.bottom + 20),
              decoration: const BoxDecoration(
                color: AppColors.backgroundAlt,
                borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Text('确认订单', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                      const Spacer(),
                      IconButton(
                        onPressed: () => Navigator.pop(sheetContext),
                        icon: const Icon(Icons.close_rounded, size: 20, color: AppColors.textMuted),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      CoverImage(
                        url: _item.cover,
                        width: 64,
                        height: 64,
                        fallbackText: _item.name,
                        radius: BorderRadius.circular(12),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _item.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              '单价 ${Formatters.money(_item.price)} · 剩余 ${_item.inventory}',
                              style: const TextStyle(fontSize: 11.5, color: AppColors.textMuted),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 28),
                  Row(
                    children: [
                      const Text('购买数量', style: TextStyle(fontSize: 13)),
                      const Spacer(),
                      _stepper(
                        count,
                        onMinus: count > 1 ? () => setSheetState(() => count--) : null,
                        onPlus: count < 5 && count < _item.inventory
                            ? () => setSheetState(() => count++)
                            : null,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  LabeledField(
                    label: '积分抵扣',
                    hint: '100 积分抵扣 1 元（选填）',
                    child: TextField(
                      controller: pointsController,
                      keyboardType: TextInputType.number,
                      onChanged: (_) => setSheetState(() {}),
                      decoration: const InputDecoration(hintText: '输入使用的积分数'),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      const Text('应付金额', style: TextStyle(fontSize: 13, color: AppColors.textMuted)),
                      const Spacer(),
                      PriceText(total, fontSize: 24),
                    ],
                  ),
                  const SizedBox(height: 20),
                  GradientButton(
                    text: '提交订单',
                    icon: Icons.shopping_bag_outlined,
                    onPressed: () async {
                      Navigator.pop(sheetContext);
                      await _createOrder(count, points);
                    },
                  ),
                ],
              ),
            );
          },
        );
      },
    );
    pointsController.dispose();
  }

  Future<void> _createOrder(int count, int points) async {
    setState(() => _busy = true);
    try {
      final beforeCount = await collectionApi.heldCollectionCount();
      final orderId = await tradeApi.normalBuy(
        goodsId: _item.id,
        itemCount: count,
        usedPoints: points,
      );
      if (!mounted) return;
      final amount = (_item.price * count - points / 100).clamp(0.01, double.infinity);
      await _showPaySheet(orderId, amount.toDouble(), beforeCount);
    } catch (e) {
      ToastUtils.showError(e.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _showPaySheet(String orderId, double amount, int beforeCount) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return Container(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
          decoration: const BoxDecoration(
            color: AppColors.backgroundAlt,
            borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Text('确认支付', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.pop(sheetContext),
                    icon: const Icon(Icons.close_rounded, size: 20, color: AppColors.textMuted),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                '订单号 $orderId',
                style: const TextStyle(fontSize: 11.5, color: AppColors.textMuted),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  const Text('应付金额', style: TextStyle(fontSize: 13, color: AppColors.textMuted)),
                  const Spacer(),
                  PriceText(amount, fontSize: 26),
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
                        '模拟支付：提交后约 3 秒自动完成支付，无需跳转第三方',
                        style: TextStyle(fontSize: 11.5, color: AppColors.textMuted, height: 1.5),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              GradientButton(
                text: '确认支付',
                onPressed: () {
                  Navigator.pop(sheetContext);
                  _doPay(orderId, beforeCount);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _doPay(String orderId, int beforeCount) async {
    LoadingDialog.show('支付确认中...');
    try {
      await tradeApi.pay(orderId, payChannel: 'MOCK');
      await tradeApi.waitForPaid(orderId);
      if (!DemoMode.enabled) {
        // 支付完成后藏品会异步创建并上链，等待持有藏品数量增加
        for (var i = 0; i < 12; i++) {
          final count = await collectionApi.heldCollectionCount();
          if (count > beforeCount) break;
          await Future<void>.delayed(const Duration(seconds: 1));
        }
      }
      LoadingDialog.hide();
      if (!mounted) return;
      await _showPaySuccess(orderId);
    } catch (e) {
      LoadingDialog.hide();
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          backgroundColor: AppColors.surfaceHigh,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: AppColors.gold.withValues(alpha: 0.14),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.hourglass_bottom_rounded, color: AppColors.gold, size: 30),
              ),
              const SizedBox(height: 14),
              const Text('支付结果确认中', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              Text(
                '订单号 $orderId\n请稍后到订单页查看支付状态',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 11.5, color: AppColors.textMuted, height: 1.6),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                _refresh();
              },
              child: const Text('留在本页'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                Get.offAll(() => const MainPage(initialIndex: 3));
              },
              child: const Text('查看订单'),
            ),
          ],
        ),
      );
    }
  }

  Future<void> _showPaySuccess(String orderId) {
    return showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.surfaceHigh,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: AppColors.success.withValues(alpha: 0.14),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check_rounded, color: AppColors.success, size: 34),
            ),
            const SizedBox(height: 16),
            const Text('支付成功', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            Text(
              '订单号 $orderId\n藏品已发放至「我的藏品」',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 11.5, color: AppColors.textMuted, height: 1.6),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              Get.to(() => const HeldCollectionsPage());
            },
            child: const Text('查看我的藏品'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              Get.offAll(() => const MainPage(initialIndex: 3));
            },
            child: const Text('查看订单'),
          ),
        ],
      ),
    );
  }

  Widget _stepper(int count, {VoidCallback? onMinus, VoidCallback? onPlus}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: onMinus,
            icon: Icon(Icons.remove_rounded, size: 16, color: onMinus == null ? AppColors.textMuted : AppColors.text),
          ),
          Text('$count', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
          IconButton(
            onPressed: onPlus,
            icon: Icon(Icons.add_rounded, size: 16, color: onPlus == null ? AppColors.textMuted : AppColors.text),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 380,
                pinned: true,
                backgroundColor: AppColors.background,
                leading: Padding(
                  padding: const EdgeInsets.all(8),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: () => Get.back(),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.45),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
                      ),
                      child: const Icon(Icons.arrow_back_ios_new_rounded, size: 16),
                    ),
                  ),
                ),
                flexibleSpace: FlexibleSpaceBar(
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      CoverImage(url: _item.cover, fallbackText: _item.name, radius: BorderRadius.zero),
                      const DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Colors.transparent, Color(0x66080A12), Color(0xFF080A12)],
                            stops: [0.4, 0.75, 1],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(18, 0, 18, 130),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              _item.name,
                              style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w900, height: 1.2),
                            ),
                          ),
                          const SizedBox(width: 10),
                          StateChip.goods(_item.state),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          PriceText(_item.price, fontSize: 30),
                          const SizedBox(width: 10),
                          Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: Text(
                              '发行 ${_item.quantity} 份',
                              style: const TextStyle(fontSize: 11.5, color: AppColors.textMuted),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      GlassCard(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                _stat('剩余库存', '${_item.inventory}', AppColors.accent),
                                _divider(),
                                _stat('已售', '${(_item.quantity - _item.inventory).clamp(0, _item.quantity)}', AppColors.gold),
                                _divider(),
                                _stat('预约', _item.canBook ? '支持' : '不支持', AppColors.primarySoft),
                              ],
                            ),
                            const SizedBox(height: 16),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: LinearProgressIndicator(
                                value: _item.soldRatio,
                                minHeight: 7,
                                backgroundColor: Colors.white.withValues(alpha: 0.06),
                                valueColor: const AlwaysStoppedAnimation(AppColors.accent),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Text(
                                  '已售 ${(_item.soldRatio * 100).toStringAsFixed(0)}%',
                                  style: const TextStyle(fontSize: 10.5, color: AppColors.textMuted),
                                ),
                                const Spacer(),
                                Text(
                                  '发售 ${Formatters.dateTime(_item.saleTime)}',
                                  style: const TextStyle(fontSize: 10.5, color: AppColors.textMuted),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      if (_item.canBook) ...[
                        const SizedBox(height: 14),
                        GlassCard(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            children: [
                              Container(
                                width: 42,
                                height: 42,
                                decoration: BoxDecoration(
                                  color: AppColors.accent.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(13),
                                ),
                                child: const Icon(Icons.event_available_rounded, color: AppColors.accent, size: 21),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      '预约发售',
                                      style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${Formatters.dateTime(_item.bookStartTime)} 至 ${Formatters.dateTime(_item.bookEndTime)}',
                                      style: const TextStyle(fontSize: 10.5, color: AppColors.textMuted),
                                    ),
                                  ],
                                ),
                              ),
                              if (_item.hasBooked)
                                const StateChip(label: '已预约', color: AppColors.success, filled: true),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: 22),
                      const Text('藏品详情', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 10),
                      Text(
                        _item.name.isEmpty ? '暂无藏品详情' : '「${_item.name}」是 Curion 平台精选的数字艺术藏品，拥有唯一链上编号与不可篡改的收藏凭证。每一份藏品均由平台审核上链，支持预约、购买与转赠。',
                        style: const TextStyle(fontSize: 13, height: 1.8, color: AppColors.textMuted),
                      ),
                      const SizedBox(height: 22),
                      GlassCard(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            KeyValueRow('藏品编号', _item.id),
                            KeyValueRow('类目', '数字艺术 / 精选'),
                            KeyValueRow('发售时间', Formatters.dateTime(_item.saleTime)),
                            KeyValueRow('上链状态', _item.state == 'SELLING' || _item.state == 'SOLD_OUT' ? '已上链' : '待上链'),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          _bottomBar(),
        ],
      ),
    );
  }

  Widget _stat(String label, String value, Color color) {
    return Expanded(
      child: Column(
        children: [
          Text(value, style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900, color: color)),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(fontSize: 10.5, color: AppColors.textMuted)),
        ],
      ),
    );
  }

  Widget _divider() {
    return Container(width: 1, height: 28, color: Colors.white.withValues(alpha: 0.07));
  }

  Widget _bottomBar() {
    String label;
    VoidCallback? action;
    bool enabled = false;
    if (_item.selling) {
      label = '立即购买';
      action = _showBuySheet;
      enabled = true;
    } else if (_item.comingSoon && _item.canBook && !_item.hasBooked) {
      label = '预约提醒';
      action = _book;
      enabled = true;
    } else if (_item.comingSoon && _item.hasBooked) {
      label = '已预约';
    } else if (_item.comingSoon) {
      label = '即将开售';
    } else if (_item.soldOut) {
      label = '已售罄';
    } else {
      label = '未开售';
    }

    return Positioned(
      left: 0,
      right: 0,
      bottom: 0,
      child: Container(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 12),
        decoration: BoxDecoration(
          color: const Color(0xFF0D101C).withValues(alpha: 0.97),
          border: Border(top: BorderSide(color: Colors.white.withValues(alpha: 0.06))),
        ),
        child: SafeArea(
          top: false,
          child: Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('当前价格', style: TextStyle(fontSize: 10.5, color: AppColors.textMuted)),
                  const SizedBox(height: 3),
                  PriceText(_item.price, fontSize: 21),
                ],
              ),
              const SizedBox(width: 18),
              Expanded(
                child: GradientButton(
                  text: label,
                  loading: _busy,
                  onPressed: enabled ? action : null,
                  gradient: _item.comingSoon && enabled ? AppColors.goldGradient : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
