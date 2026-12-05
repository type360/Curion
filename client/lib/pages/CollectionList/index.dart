import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../api/collection_api.dart';
import '../../components/app_refresh.dart';
import '../../components/cards.dart';
import '../../components/ui.dart';
import '../../theme/app_theme.dart';
import '../../utils/ToastUtils.dart';
import '../../viewmodels/models.dart';
import '../CollectionDetail/index.dart';

class CollectionListPage extends StatefulWidget {
  const CollectionListPage({super.key});

  @override
  State<CollectionListPage> createState() => _CollectionListPageState();
}

class _CollectionListPageState extends State<CollectionListPage> {
  final TextEditingController _searchController = TextEditingController();
  final List<String> _filters = ['全部', '发售中', '即将开售', '已售罄'];

  List<CollectionItem> _items = [];
  bool _loading = true;
  int _filterIndex = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    if (mounted) setState(() => _loading = true);
    try {
      final result = await collectionApi.collectionList(
        pageSize: 60,
        keyword: _searchController.text.trim(),
      );
      if (!mounted) return;
      setState(() => _items = result.list);
    } catch (e) {
      if (mounted) ToastUtils.showError(e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  List<CollectionItem> get _filtered {
    switch (_filterIndex) {
      case 1:
        return _items.where((e) => e.state == 'SELLING').toList();
      case 2:
        return _items.where((e) => e.comingSoon).toList();
      case 3:
        return _items.where((e) => e.state == 'SOLD_OUT').toList();
      default:
        return _items;
    }
  }

  Future<void> _openDetail(CollectionItem item) async {
    await Get.to(() => CollectionDetailPage(item: item));
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final canPop = Navigator.of(context).canPop();
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 0),
              child: Row(
                children: [
                  if (canPop)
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
                  const Expanded(
                    child: Text(
                      '藏品市场',
                      style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, letterSpacing: 0.4),
                    ),
                  ),
                  IconButton(
                    onPressed: _load,
                    icon: const Icon(Icons.refresh_rounded, color: AppColors.textMuted),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 0),
              child: TextField(
                controller: _searchController,
                textInputAction: TextInputAction.search,
                onSubmitted: (_) => _load(),
                decoration: InputDecoration(
                  hintText: '搜索藏品名称',
                  prefixIcon: const Icon(Icons.search_rounded, size: 20, color: AppColors.textMuted),
                  suffixIcon: IconButton(
                    onPressed: _load,
                    icon: const Icon(Icons.arrow_forward_rounded, size: 18, color: AppColors.accent),
                  ),
                ),
              ),
            ),
            SizedBox(
              height: 52,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(18, 12, 18, 4),
                itemCount: _filters.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final selected = index == _filterIndex;
                  return GestureDetector(
                    onTap: () => setState(() => _filterIndex = index),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
                      decoration: BoxDecoration(
                        gradient: selected ? AppColors.brandGradient : null,
                        color: selected ? null : Colors.white.withValues(alpha: 0.05),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: selected ? Colors.transparent : Colors.white.withValues(alpha: 0.08),
                        ),
                      ),
                      child: Text(
                        _filters[index],
                        style: TextStyle(
                          fontSize: 12.5,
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
                            child: EmptyState(text: '没有找到相关藏品', icon: Icons.search_off_rounded),
                          )
                        else
                          SliverPadding(
                            padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
                            sliver: SliverGrid(
                              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                crossAxisSpacing: 12,
                                mainAxisSpacing: 12,
                                mainAxisExtent: 254,
                              ),
                              delegate: SliverChildBuilderDelegate(
                                (context, index) {
                                  final item = _filtered[index];
                                  return CollectionGridCard(item: item, onTap: () => _openDetail(item));
                                },
                                childCount: _filtered.length,
                              ),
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
