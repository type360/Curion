import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../api/collection_api.dart';
import '../../components/app_refresh.dart';
import '../../components/cards.dart';
import '../../components/ui.dart';
import '../../theme/app_theme.dart';
import '../../utils/Formatters.dart';
import '../../utils/ToastUtils.dart';
import '../../viewmodels/models.dart';

class HeldCollectionsPage extends StatefulWidget {
  const HeldCollectionsPage({super.key});

  @override
  State<HeldCollectionsPage> createState() => _HeldCollectionsPageState();
}

class _HeldCollectionsPageState extends State<HeldCollectionsPage> {
  bool _loading = true;
  List<HeldCollectionItem> _items = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (mounted) setState(() => _loading = true);
    try {
      final result = await collectionApi.heldCollectionList(pageSize: 50);
      if (!mounted) return;
      setState(() => _items = result.list);
    } catch (e) {
      if (mounted) ToastUtils.showError(e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _showDetail(HeldCollectionItem item) {
    showAppSheet(
      context,
      SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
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
            const SizedBox(height: 18),
            Row(
              children: [
                CoverImage(
                  url: item.cover,
                  width: 96,
                  height: 96,
                  fallbackText: item.name,
                  radius: BorderRadius.circular(18),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 8),
                      StateChip(label: item.rarityLabel, color: rarityColor(item.rarity), filled: true),
                      const SizedBox(height: 10),
                      PriceText(item.referencePrice, fontSize: 22),
                    ],
                  ),
                ),
              ],
            ),
            const Divider(height: 30),
            KeyValueRow('藏品编号', item.serialNo.isEmpty ? '--' : item.serialNo),
            KeyValueRow('链上编号', item.assetId.isEmpty ? '--' : item.assetId),
            KeyValueRow('稀有度', item.rarityLabel),
            KeyValueRow('购入价格', Formatters.money(item.purchasePrice)),
            KeyValueRow('参考价格', Formatters.money(item.referencePrice)),
            KeyValueRow('持有时间', Formatters.dateTime(item.holdTime)),
            KeyValueRow('状态', item.state == 'ACTIVE' ? '已上链' : item.state),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: GhostButton(
                    text: '转赠',
                    icon: Icons.swap_horiz_rounded,
                    onPressed: () {
                      Navigator.pop(context);
                      _transfer(item);
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: GhostButton(
                    text: '销毁',
                    icon: Icons.delete_outline_rounded,
                    color: AppColors.danger,
                    onPressed: () {
                      Navigator.pop(context);
                      _destroy(item);
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _transfer(HeldCollectionItem item) async {
    final controller = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surfaceHigh,
        title: const Text('转赠藏品', style: TextStyle(fontSize: 16)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '请输入接收人的用户 ID，转赠后不可撤销。',
              style: TextStyle(fontSize: 12, color: AppColors.textMuted),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(hintText: '接收人用户 ID'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('取消')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('确认转赠')),
        ],
      ),
    );
    if (confirmed != true) return;
    final receiver = controller.text.trim();
    if (receiver.isEmpty) {
      ToastUtils.showError('请输入接收人用户 ID');
      return;
    }
    LoadingDialog.show('转赠中...');
    try {
      await collectionApi.transfer(item.id, receiver);
      LoadingDialog.hide();
      ToastUtils.showSuccess('转赠成功');
      _load();
    } catch (e) {
      LoadingDialog.hide();
      ToastUtils.showError(e.toString());
    }
  }

  Future<void> _destroy(HeldCollectionItem item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surfaceHigh,
        title: const Text('销毁藏品', style: TextStyle(fontSize: 16)),
        content: Text(
          '销毁后「${item.name}」将永久不可恢复，确定继续吗？',
          style: const TextStyle(fontSize: 12.5),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('取消')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('确认销毁', style: TextStyle(color: AppColors.danger)),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    LoadingDialog.show('销毁中...');
    try {
      await collectionApi.destroy(item.id);
      LoadingDialog.hide();
      ToastUtils.showSuccess('藏品已销毁');
      _load();
    } catch (e) {
      LoadingDialog.hide();
      ToastUtils.showError(e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    final totalValue = _items.fold<double>(0, (sum, e) => sum + e.referencePrice);
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 18, 8),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Get.back(),
                    icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
                  ),
                  const Text(
                    '我的藏品',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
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
              child: GlassCard(
                gradient: AppColors.brandGradient,
                color: Colors.transparent,
                padding: const EdgeInsets.all(18),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            '持有藏品',
                            style: TextStyle(fontSize: 11.5, color: Colors.white70),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '${_items.length}',
                            style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w900),
                          ),
                        ],
                      ),
                    ),
                    Container(width: 1, height: 36, color: Colors.white24),
                    const SizedBox(width: 18),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            '参考总价值',
                            style: TextStyle(fontSize: 11.5, color: Colors.white70),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            Formatters.money(totalValue),
                            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator(color: AppColors.accent))
                  : AppRefresh(
                      onRefresh: _load,
                      slivers: [
                        if (_items.isEmpty)
                          const SliverFillRemaining(
                            hasScrollBody: false,
                            child: EmptyState(
                              text: '还没有藏品，去市场看看吧',
                              icon: Icons.auto_awesome_mosaic_outlined,
                            ),
                          )
                        else
                          SliverPadding(
                            padding: const EdgeInsets.fromLTRB(18, 10, 18, 24),
                            sliver: SliverList.separated(
                              itemCount: _items.length,
                              separatorBuilder: (_, __) => const SizedBox(height: 12),
                              itemBuilder: (context, index) {
                                final item = _items[index];
                                return HeldCollectionCard(
                                  item: item,
                                  onTap: () => _showDetail(item),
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
