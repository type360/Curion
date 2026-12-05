import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../api/box_api.dart';
import '../../api/collection_api.dart';
import '../../api/trade_api.dart';
import '../../components/app_refresh.dart';
import '../../components/ui.dart';
import '../../theme/app_theme.dart';
import '../../utils/DioRequest.dart';
import '../../utils/Formatters.dart';
import '../../utils/ToastUtils.dart';
import '../../viewmodels/models.dart';
import '../HeldCollections/index.dart';
import '../Main/index.dart';

class BoxListPage extends StatefulWidget {
  final int initialTab;

  const BoxListPage({super.key, this.initialTab = 0});

  @override
  State<BoxListPage> createState() => _BoxListPageState();
}

class _BoxListPageState extends State<BoxListPage> {
  int _tab = 0;
  bool _loading = true;
  List<BlindBoxModel> _boxes = [];
  List<HeldBoxItem> _held = [];

  @override
  void initState() {
    super.initState();
    _tab = widget.initialTab.clamp(0, 1);
    _load();
  }

  Future<void> _load() async {
    if (mounted) setState(() => _loading = true);
    try {
      final boxes = await boxApi.boxList(pageSize: 30);
      final held = await boxApi.heldBoxList(pageSize: 30);
      if (!mounted) return;
      setState(() {
        _boxes = boxes.list;
        _held = held.list;
      });
    } catch (e) {
      if (mounted) ToastUtils.showError(e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _showBoxDetail(BlindBoxModel box) async {
    showAppSheet(
      context,
      SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: IconButton(
                    onPressed: () => Get.back(),
                    icon: const Icon(Icons.close_rounded, size: 20, color: AppColors.textMuted),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CoverImage(
                  url: box.cover,
                  width: 116,
                  height: 116,
                  fallbackText: box.name,
                  radius: BorderRadius.circular(18),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(box.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          StateChip.goods(box.state),
                          const SizedBox(width: 8),
                          StateChip(label: '盲盒', color: AppColors.gold, filled: true),
                        ],
                      ),
                      const SizedBox(height: 12),
                      PriceText(box.price, fontSize: 26),
                      const SizedBox(height: 6),
                      Text(
                        '库存 ${box.inventory} / ${box.quantity}',
                        style: const TextStyle(fontSize: 11.5, color: AppColors.textMuted),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            const Text('盲盒说明', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            Text(
              box.detail.isEmpty
                  ? '开启盲盒可获得随机稀有度数字藏品，藏品将直接发放至「我的藏品」。'
                  : box.detail,
              style: const TextStyle(fontSize: 12.5, height: 1.7, color: AppColors.textMuted),
            ),
            const SizedBox(height: 14),
            GlassCard(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: const [
                  KeyValueRow('玩法', '随机分配 · 未开启可转赠'),
                  KeyValueRow('发放', '支付成功后自动发放至账户'),
                  KeyValueRow('稀有度', '普通 / 稀有 / 史诗 / 传说 / 神话'),
                ],
              ),
            ),
            const SizedBox(height: 22),
            GradientButton(
              text: box.selling ? '立即购买盲盒' : box.stateLabel,
              icon: Icons.card_giftcard_rounded,
              gradient: AppColors.goldGradient,
              onPressed: box.selling ? () {
                Navigator.pop(context);
                _confirmBuy(box);
              } : null,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmBuy(BlindBoxModel box) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surfaceHigh,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.card_giftcard_rounded, size: 40, color: AppColors.gold),
            const SizedBox(height: 12),
            Text(box.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            PriceText(box.price, fontSize: 24),
            const SizedBox(height: 12),
            const Text(
              '购买后将获得一个未开启的盲盒，可前往「我的盲盒」开启。',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 11.5, color: AppColors.textMuted, height: 1.6),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('取消')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('确认购买')),
        ],
      ),
    );
    if (confirmed != true) return;

    LoadingDialog.show('正在购买盲盒...');
    try {
      final before = DemoMode.enabled ? 0 : (await boxApi.heldBoxList(pageSize: 50)).total;
      final orderId = await tradeApi.normalBuy(goodsId: box.id, goodsType: 'BLIND_BOX');
      await tradeApi.pay(orderId, payChannel: 'MOCK');
      await tradeApi.waitForPaid(orderId);
      if (!DemoMode.enabled) {
        // 等待订单支付回调后盲盒条目分配到当前用户
        for (var i = 0; i < 12; i++) {
          final held = await boxApi.heldBoxList(pageSize: 50);
          if (held.total > before) break;
          await Future<void>.delayed(const Duration(seconds: 1));
        }
      } else {
        await Future<void>.delayed(const Duration(milliseconds: 800));
      }
      LoadingDialog.hide();
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          backgroundColor: AppColors.surfaceHigh,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 62,
                height: 62,
                decoration: BoxDecoration(
                  color: AppColors.gold.withValues(alpha: 0.14),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.card_giftcard_rounded, color: AppColors.gold, size: 32),
              ),
              const SizedBox(height: 14),
              const Text('购买成功', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              Text(
                DemoMode.enabled ? '演示模式：盲盒已放入「我的盲盒」' : '盲盒已发放，请前往「我的盲盒」开启',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 11.5, color: AppColors.textMuted),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                setState(() => _tab = 1);
                _load();
              },
              child: const Text('稍后查看'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                Get.offAll(() => const MainPage(initialIndex: 2, boxInitialTab: 1));
              },
              child: const Text('去开启'),
            ),
          ],
        ),
      );
    } catch (e) {
      LoadingDialog.hide();
      ToastUtils.showError(e.toString());
    }
  }

  Future<void> _openBox(HeldBoxItem item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surfaceHigh,
        title: const Text('开启盲盒', style: TextStyle(fontSize: 16)),
        content: const Text('开启后盲盒内的藏品将自动发放至「我的藏品」，确定开启吗？', style: TextStyle(fontSize: 12.5)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('再等等')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('立即开启')),
        ],
      ),
    );
    if (confirmed != true) return;
    LoadingDialog.show('开启中...');
    try {
      final before = DemoMode.enabled ? 0 : await collectionApi.heldCollectionCount();
      await boxApi.openBlindBox(item.itemId.isEmpty ? item.id : item.itemId);
      HeldCollectionItem? reward;
      if (!DemoMode.enabled) {
        // 开盒后由事件异步创建持有藏品并上链，轮询等待结果
        for (var i = 0; i < 12; i++) {
          await Future<void>.delayed(const Duration(seconds: 1));
          final list = await collectionApi.heldCollectionList(pageSize: 50);
          if (list.total > before) {
            reward = list.list.first;
            break;
          }
        }
      } else {
        await Future<void>.delayed(const Duration(milliseconds: 800));
      }
      LoadingDialog.hide();
      if (!mounted) return;
      final obtained = reward;
      await showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          backgroundColor: AppColors.surfaceHigh,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (obtained != null) ...[
                CoverImage(
                  url: obtained.cover,
                  width: 130,
                  height: 130,
                  fallbackText: obtained.name,
                  radius: BorderRadius.circular(18),
                ),
                const SizedBox(height: 14),
                Text(
                  obtained.name,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 6),
                Text(
                  '稀有度 ${obtained.rarityLabel}',
                  style: const TextStyle(fontSize: 11.5, color: AppColors.gold),
                ),
              ] else ...[
                Container(
                  width: 66,
                  height: 66,
                  decoration: BoxDecoration(gradient: AppColors.goldGradient, shape: BoxShape.circle),
                  child: const Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 32),
                ),
                const SizedBox(height: 16),
                const Text('开盒处理中', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                const Text(
                  '藏品发放需要几秒钟，请稍后到「我的藏品」查看',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 11.5, color: AppColors.textMuted),
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('知道了'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                Get.to(() => const HeldCollectionsPage());
              },
              child: const Text('查看我的藏品'),
            ),
          ],
        ),
      );
      _load();
    } catch (e) {
      LoadingDialog.hide();
      ToastUtils.showError(e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    final canPop = Navigator.of(context).canPop();
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 14, 18, 6),
              child: Row(
                children: [
                  if (canPop) ...[
                    InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () => Get.back(),
                      child: Container(
                        width: 38,
                        height: 38,
                        margin: const EdgeInsets.only(right: 10),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.05),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.white.withValues(alpha: 0.07)),
                        ),
                        child: const Icon(Icons.arrow_back_ios_new_rounded, size: 15),
                      ),
                    ),
                  ],
                  const Text(
                    '盲盒',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, letterSpacing: 0.4),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.gold.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      '未知惊喜',
                      style: TextStyle(fontSize: 10, color: AppColors.gold, fontWeight: FontWeight.w700),
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: _load,
                    icon: const Icon(Icons.refresh_rounded, color: AppColors.textMuted),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Row(
                children: [
                  _tabButton('盲盒商店', 0),
                  const SizedBox(width: 10),
                  _tabButton('我的盲盒 ${_held.length}', 1),
                ],
              ),
            ),
            const SizedBox(height: 6),
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator(color: AppColors.accent))
                  : _tab == 0
                      ? _boxGrid()
                      : _heldList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tabButton(String text, int index) {
    final selected = _tab == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _tab = index),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 11),
          decoration: BoxDecoration(
            gradient: selected ? AppColors.brandGradient : null,
            color: selected ? null : Colors.white.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? Colors.transparent : Colors.white.withValues(alpha: 0.07),
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            text,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
              color: selected ? Colors.white : AppColors.textMuted,
            ),
          ),
        ),
      ),
    );
  }

  Widget _boxGrid() {
    return AppRefresh(
      onRefresh: _load,
      slivers: [
        if (_boxes.isEmpty)
          const SliverFillRemaining(
            hasScrollBody: false,
            child: EmptyState(text: '盲盒即将上线', icon: Icons.card_giftcard_outlined),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(18, 10, 18, 24),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                mainAxisExtent: 268,
              ),
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final box = _boxes[index];
                  return GlassCard(
                    padding: EdgeInsets.zero,
                    onTap: () => _showBoxDetail(box),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Stack(
                          children: [
                            AspectRatio(
                              aspectRatio: 1.05,
                              child: CoverImage(
                                url: box.cover,
                                fallbackText: box.name,
                                radius: const BorderRadius.vertical(top: Radius.circular(20)),
                              ),
                            ),
                            const Positioned(
                              left: 10,
                              top: 10,
                              child: StateChip(label: '盲盒', color: AppColors.gold, filled: true),
                            ),
                            Positioned(
                              right: 10,
                              bottom: 10,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: 0.5),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  '剩余 ${box.inventory}',
                                  style: const TextStyle(fontSize: 9.5, color: Colors.white70),
                                ),
                              ),
                            ),
                          ],
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                box.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  PriceText(box.price, fontSize: 16),
                                  const Spacer(),
                                  Text(
                                    box.stateLabel,
                                    style: const TextStyle(fontSize: 10, color: AppColors.textMuted),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
                childCount: _boxes.length,
              ),
            ),
          ),
      ],
    );
  }

  Widget _heldList() {
    return AppRefresh(
      onRefresh: _load,
      slivers: [
        if (_held.isEmpty)
          const SliverFillRemaining(
            hasScrollBody: false,
            child: EmptyState(text: '还没有盲盒，去商店看看吧', icon: Icons.inventory_2_outlined),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(18, 10, 18, 24),
            sliver: SliverList.separated(
              itemCount: _held.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final item = _held[index];
                return GlassCard(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      CoverImage(
                        url: item.cover,
                        width: 82,
                        height: 82,
                        fallbackText: item.name,
                        radius: BorderRadius.circular(14),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              '获得时间 ${Formatters.dateTime(item.buyTime)}',
                              style: const TextStyle(fontSize: 10.5, color: AppColors.textMuted),
                            ),
                            const SizedBox(height: 8),
                            PriceText(item.price, fontSize: 15),
                          ],
                        ),
                      ),
                      SizedBox(
                        width: 92,
                        child: GradientButton(
                          text: '开启',
                          height: 38,
                          gradient: AppColors.goldGradient,
                          onPressed: () => _openBox(item),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}
