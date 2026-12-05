import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../api/box_api.dart';
import '../../api/collection_api.dart';
import '../../components/app_refresh.dart';
import '../../components/cards.dart';
import '../../components/ui.dart';
import '../../stores/UserController.dart';
import '../../theme/app_theme.dart';
import '../../utils/DioRequest.dart';
import '../../utils/ToastUtils.dart';
import '../../viewmodels/models.dart';
import '../BoxList/index.dart';
import '../CollectionDetail/index.dart';
import '../CollectionList/index.dart';
import '../HeldCollections/index.dart';
import '../Invite/index.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  bool _loading = true;
  List<CollectionItem> _collections = [];
  List<BlindBoxModel> _boxes = [];

  @override
  void initState() {
    super.initState();
    _load();
    DemoMode.notifier.addListener(_handleDemoModeChanged);
    final userController = Get.find<UserController>();
    if (userController.user.value == null) userController.load();
  }

  void _handleDemoModeChanged() {
    // 从临时演示兜底恢复为真实连接时，自动重新加载真实数据
    if (!DemoMode.enabled && mounted) {
      _load();
    }
  }

  @override
  void dispose() {
    DemoMode.notifier.removeListener(_handleDemoModeChanged);
    super.dispose();
  }

  Future<void> _load() async {
    if (mounted) setState(() => _loading = true);
    try {
      final collections = await collectionApi.collectionList(pageSize: 50);
      final boxes = await boxApi.boxList(pageSize: 10);
      if (!mounted) return;
      setState(() {
        _collections = collections.list;
        _boxes = boxes.list;
      });
    } catch (e) {
      if (mounted) ToastUtils.showError(e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _retry() async {
    await DemoMode.setEnabled(false);
    await _load();
  }

  void _openDetail(CollectionItem item) async {
    await Get.to(() => CollectionDetailPage(item: item));
    _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: AppRefresh(
        onRefresh: _load,
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 28),
              child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _header(),
              ValueListenableBuilder<bool>(
                valueListenable: DemoMode.notifier,
                builder: (context, demo, _) => demo ? _demoBanner() : const SizedBox.shrink(),
              ),
              _quickActions(),
              _banner(),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: SectionHeader(
                  title: '正在发售',
                  subtitle: '精选数字藏品',
                  action: _more('全部', () => Get.to(() => const CollectionListPage())),
                ),
              ),
              _sellingList(),
              const SizedBox(height: 6),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: SectionHeader(
                  title: '即将开售',
                  subtitle: '提前预约不错过',
                ),
              ),
              _comingList(),
              const SizedBox(height: 6),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: SectionHeader(
                  title: '盲盒专区',
                  subtitle: '开启未知惊喜',
                  action: _more('进入', () => Get.to(() => const BoxListPage())),
                ),
              ),
              _boxList(),
            ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _header() {
    final user = Get.find<UserController>().user.value;
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 10, 18, 14),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.28),
                    blurRadius: 16,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Image.asset('assets/branding/curion_icon_512.png', fit: BoxFit.cover),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Text(
                        'Curion',
                        style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900, letterSpacing: 0.6),
                      ),
                      const SizedBox(width: 8),
                      ValueListenableBuilder<bool>(
                        valueListenable: DemoMode.notifier,
                        builder: (context, demo, _) => demo ? const DemoBadge() : const SizedBox.shrink(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${greetingText()} · ${user?.nickName ?? '数字艺术收藏家'}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 11.5, color: AppColors.textMuted),
                  ),
                ],
              ),
            ),
            _circleIcon(Icons.notifications_none_rounded, () => ToastUtils.show('暂无新消息')),
          ],
        ),
      ),
    );
  }

  Widget _circleIcon(IconData icon, VoidCallback onTap) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white.withValues(alpha: 0.07)),
        ),
        child: Icon(icon, size: 20, color: AppColors.textMuted),
      ),
    );
  }

  Widget _demoBanner() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 0, 18, 12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        decoration: BoxDecoration(
          color: AppColors.gold.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.gold.withValues(alpha: 0.25)),
        ),
        child: Row(
          children: [
            const Icon(Icons.cloud_off_outlined, size: 15, color: AppColors.gold),
            const SizedBox(width: 8),
            const Expanded(
              child: Text(
                '后端服务未连接，当前展示演示数据',
                style: TextStyle(fontSize: 11, color: AppColors.gold),
              ),
            ),
            GestureDetector(
              onTap: _retry,
              child: const Text(
                '重试连接',
                style: TextStyle(fontSize: 11, color: AppColors.accent, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _quickActions() {
    final items = [
      (Icons.bolt_rounded, '正在发售', AppColors.gold, () => Get.to(() => const CollectionListPage())),
      (Icons.auto_awesome_mosaic_rounded, '我的藏品', AppColors.accent, () => Get.to(() => const HeldCollectionsPage())),
      (Icons.card_giftcard_rounded, '邀请有礼', AppColors.primarySoft, () => Get.to(() => const InvitePage())),
      (Icons.emoji_events_rounded, '排行榜', AppColors.success, () => Get.to(() => const InvitePage())),
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 2, 18, 16),
      child: GlassCard(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
        child: Row(
          children: items.map((item) {
            return Expanded(
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: item.$4,
                child: Column(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: item.$3.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: item.$3.withValues(alpha: 0.25)),
                      ),
                      child: Icon(item.$1, color: item.$3, size: 22),
                    ),
                    const SizedBox(height: 8),
                    Text(item.$2, style: const TextStyle(fontSize: 11.5, color: AppColors.text)),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _banner() {
    final featured = _collections.where((e) => e.state == 'SELLING').take(3).toList();
    if (featured.isEmpty) {
      if (_loading) {
        return const Padding(
          padding: EdgeInsets.symmetric(horizontal: 18),
          child: SizedBox(
            height: 180,
            child: Center(child: CircularProgressIndicator(color: AppColors.accent)),
          ),
        );
      }
      return const SizedBox.shrink();
    }
    return CarouselSlider.builder(
      itemCount: featured.length,
      options: CarouselOptions(
        height: 186,
        viewportFraction: 0.9,
        enlargeCenterPage: true,
        enlargeFactor: 0.12,
        autoPlay: true,
        autoPlayInterval: const Duration(seconds: 5),
        padEnds: false,
        scrollPhysics: const BouncingScrollPhysics(),
      ),
      itemBuilder: (context, index, realIndex) {
        final item = featured[index];
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: GestureDetector(
            onTap: () => _openDetail(item),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(22),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CoverImage(url: item.cover, fallbackText: item.name, radius: BorderRadius.circular(22)),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withValues(alpha: 0.25),
                          Colors.black.withValues(alpha: 0.85),
                        ],
                        stops: const [0.25, 0.55, 1],
                      ),
                    ),
                  ),
                  Positioned(
                    left: 16,
                    right: 16,
                    bottom: 14,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'FEATURED / 精选首发',
                                style: TextStyle(fontSize: 10, color: AppColors.accent, letterSpacing: 1),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                item.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
                              ),
                              const SizedBox(height: 5),
                              Row(
                                children: [
                                  PriceText(item.price, fontSize: 15),
                                  const SizedBox(width: 8),
                                  Text(
                                    '剩余 ${item.inventory} 份',
                                    style: const TextStyle(fontSize: 11, color: Colors.white70),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
                          ),
                          child: const Text(
                            '立即查看',
                            style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _more(String text, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Row(
        children: [
          Text(text, style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
          const Icon(Icons.chevron_right_rounded, size: 16, color: AppColors.textMuted),
        ],
      ),
    );
  }

  Widget _sellingList() {
    final selling = _collections.where((e) => e.state == 'SELLING').toList();
    if (selling.isEmpty) {
      return SizedBox(
        height: 160,
        child: _loading
            ? const Center(child: CircularProgressIndicator(color: AppColors.accent))
            : const EmptyState(text: '暂无正在发售的藏品'),
      );
    }
    return SizedBox(
      height: 252,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(18, 4, 18, 4),
        itemCount: selling.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final item = selling[index];
          return CollectionGridCard(
            item: item,
            width: 162,
            onTap: () => _openDetail(item),
          );
        },
      ),
    );
  }

  Widget _comingList() {
    final coming = _collections.where((e) => e.comingSoon).take(3).toList();
    if (coming.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(horizontal: 18),
        child: EmptyState(text: '暂无预约中的藏品', icon: Icons.event_busy_outlined),
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Column(
        children: coming.map((item) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: CollectionWideCard(item: item, onTap: () => _openDetail(item)),
          );
        }).toList(),
      ),
    );
  }

  Widget _boxList() {
    if (_boxes.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(horizontal: 18),
        child: EmptyState(text: '盲盒即将上线', icon: Icons.card_giftcard_outlined),
      );
    }
    return SizedBox(
      height: 236,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(18, 4, 18, 4),
        itemCount: _boxes.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final box = _boxes[index];
          return BlindBoxCard(
            box: box,
            onTap: () => Get.to(() => const BoxListPage()),
          );
        },
      ),
    );
  }
}
