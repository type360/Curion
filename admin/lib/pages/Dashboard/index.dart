import 'package:flutter/material.dart';

import '../../api/admin_api.dart';
import '../../components/charts.dart';
import '../../components/ui.dart';
import '../../theme/app_theme.dart';
import '../../utils/DioRequest.dart';
import '../../utils/Formatters.dart';
import '../../utils/ToastUtils.dart';
import '../../viewmodels/models.dart';

class DashboardPage extends StatefulWidget {
  final ValueChanged<int> onNavigate;

  const DashboardPage({super.key, required this.onNavigate});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  bool _loading = true;
  int _collectionTotal = 0;
  int _userTotal = 0;
  int _boxTotal = 0;
  List<CollectionItem> _collections = [];
  List<BlindBoxItem> _boxes = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load({bool notify = false}) async {
    // 手动刷新时保留当前看板内容，只做轻量数据更新
    if (mounted && !notify) setState(() => _loading = true);
    try {
      final collections = await adminApi.collectionList(pageSize: 100);
      final users = await adminApi.userList(pageSize: 100);
      final boxes = await adminApi.blindBoxList(pageSize: 100);
      if (!mounted) return;
      setState(() {
        _collections = collections.list;
        _collectionTotal = collections.total;
        _userTotal = users.total;
        _boxTotal = boxes.total;
        _boxes = boxes.list;
      });
      if (notify) ToastUtils.showSuccess('看板数据已刷新');
    } catch (e) {
      if (mounted) ToastUtils.showError(e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _retry() async {
    await DemoMode.setEnabled(false);
    await _load(notify: true);
  }

  int get _sellingCount => _collections.where((e) => e.selling).length;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final content = SingleChildScrollView(
          padding: const EdgeInsets.all(22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PageHeader(
                title: '数据看板',
                subtitle: '实时掌握藏品发行、用户增长与盲盒运营情况',
                actions: [
                  SecondaryButton(
                    text: '刷新数据',
                    icon: Icons.refresh_rounded,
                    onPressed: () => _load(notify: true),
                  ),
                  PrimaryButton(
                    text: '新建藏品',
                    icon: Icons.add_rounded,
                    onPressed: () => widget.onNavigate(1),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              ValueListenableBuilder<bool>(
                valueListenable: DemoMode.notifier,
                builder: (context, demo, _) => demo
                    ? Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: DemoBanner(onRetry: _retry),
                      )
                    : const SizedBox.shrink(),
              ),
              _kpiGrid(width),
              const SizedBox(height: 16),
              if (width >= 1000)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 7, child: _trendCard()),
                    const SizedBox(width: 16),
                    Expanded(flex: 4, child: _distributionCard()),
                  ],
                )
              else ...[
                _trendCard(),
                const SizedBox(height: 16),
                _distributionCard(),
              ],
              const SizedBox(height: 16),
              if (width >= 1000)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 7, child: _recentCollectionsCard()),
                    const SizedBox(width: 16),
                    Expanded(flex: 4, child: _quickActionsCard()),
                  ],
                )
              else ...[
                _recentCollectionsCard(),
                const SizedBox(height: 16),
                _quickActionsCard(),
              ],
              const SizedBox(height: 24),
            ],
          ),
        );
        return _loading
            ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
            : content;
      },
    );
  }

  Widget _kpiGrid(double width) {
    final columns = width >= 1100 ? 4 : (width >= 620 ? 2 : 1);
    final gap = 14.0;
    final itemWidth = (width - 44 - gap * (columns - 1)) / columns;
    final items = [
      KpiCard(
        label: '藏品总数',
        value: '$_collectionTotal',
        hint: '已上链',
        icon: Icons.layers_rounded,
        color: AppColors.primary,
      ),
      KpiCard(
        label: '在售藏品',
        value: '$_sellingCount',
        hint: '发售中',
        icon: Icons.local_fire_department_rounded,
        color: AppColors.gold,
      ),
      KpiCard(
        label: '注册用户',
        value: '$_userTotal',
        hint: '正常状态',
        icon: Icons.people_alt_rounded,
        color: AppColors.accent,
      ),
      KpiCard(
        label: '盲盒总数',
        value: '$_boxTotal',
        hint: '运营中',
        icon: Icons.card_giftcard_rounded,
        color: AppColors.success,
      ),
    ];
    return Wrap(
      spacing: gap,
      runSpacing: gap,
      children: items.map((e) => SizedBox(width: itemWidth, child: e)).toList(),
    );
  }

  Widget _trendCard() {
    return AdminCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('近 7 日成交趋势', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.07),
                  borderRadius: BorderRadius.circular(5),
                ),
                child: const Text('交易笔数', style: TextStyle(fontSize: 9.5, color: AppColors.primary)),
              ),
              const Spacer(),
              ValueListenableBuilder<bool>(
                valueListenable: DemoMode.notifier,
                builder: (context, demo, _) => Text(
                  demo ? '演示数据' : '实时统计',
                  style: const TextStyle(fontSize: 10.5, color: AppColors.textLight),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          TrendBarChart(
            values: const [12, 18, 9, 24, 16, 30, 22],
            labels: const ['周一', '周二', '周三', '周四', '周五', '周六', '周日'],
          ),
        ],
      ),
    );
  }

  Widget _distributionCard() {
    final selling = _collections.where((e) => e.selling).length.toDouble();
    final coming = _collections.where((e) => e.comingSoon).length.toDouble();
    final soldOut = _collections.where((e) => e.soldOut).length.toDouble();
    final others = (_collections.length - selling - coming - soldOut).clamp(0, double.infinity).toDouble();
    return AdminCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('藏品状态分布', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
          const SizedBox(height: 18),
          DonutChart(
            centerLabel: '藏品总数',
            centerValue: '${_collections.length}',
            segments: [
              DonutSegment('发售中', selling, AppColors.success),
              DonutSegment('待开售', coming, AppColors.gold),
              DonutSegment('已售罄', soldOut, AppColors.danger),
              DonutSegment('其他', others, AppColors.textLight),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.fieldBg,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                const Icon(Icons.inventory_2_outlined, size: 16, color: AppColors.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '盲盒库存 ${_boxes.fold<int>(0, (sum, e) => sum + e.inventory)} 份',
                    style: const TextStyle(fontSize: 11.5, color: AppColors.textMuted),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _recentCollectionsCard() {
    final recent = _collections.take(5).toList();
    return AdminCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('最近藏品', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
              const Spacer(),
              TextButton(
                onPressed: () => widget.onNavigate(1),
                child: const Text('查看全部', style: TextStyle(fontSize: 11.5)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (recent.isEmpty)
            const EmptyView(text: '暂无藏品', icon: Icons.layers_outlined)
          else
            ...recent.map((item) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 7),
                child: Row(
                  children: [
                    CoverThumb(url: item.cover, size: 42, fallback: item.name),
                    const SizedBox(width: 11),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '库存 ${item.inventory} / ${item.quantity}',
                            style: const TextStyle(fontSize: 10.5, color: AppColors.textLight),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      Formatters.money(item.price),
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.text),
                    ),
                    const SizedBox(width: 12),
                    StatusBadge.goods(item.state),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }

  Widget _quickActionsCard() {
    final actions = [
      (Icons.add_box_outlined, '新建藏品', '发布新的数字藏品', AppColors.primary, 1),
      (Icons.card_giftcard_outlined, '新建盲盒', '配置盲盒与稀有度', AppColors.gold, 2),
      (Icons.people_outline_rounded, '用户管理', '冻结 / 解冻用户账号', AppColors.accent, 3),
      (Icons.settings_outlined, '系统设置', '服务地址与运行状态', AppColors.success, 4),
    ];
    return AdminCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('快捷入口', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          ...actions.map((action) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: () => widget.onNavigate(action.$5),
                child: Container(
                  padding: const EdgeInsets.all(11),
                  decoration: BoxDecoration(
                    color: AppColors.fieldBg,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: action.$4.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(9),
                        ),
                        child: Icon(action.$1, size: 17, color: action.$4),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              action.$2,
                              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              action.$3,
                              style: const TextStyle(fontSize: 10, color: AppColors.textLight),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right_rounded, size: 17, color: AppColors.textLight),
                    ],
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
