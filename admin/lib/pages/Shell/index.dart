import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../api/admin_api.dart';
import '../../components/ui.dart';
import '../../stores/TokenManager.dart';
import '../../theme/app_theme.dart';
import '../../utils/DioRequest.dart';
import '../../viewmodels/models.dart';
import '../BlindBoxes/index.dart';
import '../Collections/index.dart';
import '../Dashboard/index.dart';
import '../Login/index.dart';
import '../Settings/index.dart';
import '../Users/index.dart';

class ShellPage extends StatefulWidget {
  const ShellPage({super.key});

  @override
  State<ShellPage> createState() => _ShellPageState();
}

class _ShellPageState extends State<ShellPage> {
  int _index = 0;
  AdminUser? _admin;
  late final List<Widget> _pages;

  static const _navItems = [
    (Icons.dashboard_outlined, Icons.dashboard_rounded, '数据看板'),
    (Icons.layers_outlined, Icons.layers_rounded, '藏品管理'),
    (Icons.card_giftcard_outlined, Icons.card_giftcard_rounded, '盲盒管理'),
    (Icons.people_outline_rounded, Icons.people_rounded, '用户管理'),
    (Icons.settings_outlined, Icons.settings_rounded, '系统设置'),
  ];

  @override
  void initState() {
    super.initState();
    final tabParam = int.tryParse(Uri.base.queryParameters['tab'] ?? '');
    final savedTab = tokenManager.currentTab;
    // 已保存的页签优先，保证浏览器刷新停留在当前页面；首次访问再使用 URL 参数
    final initialTab = savedTab > 0 ? savedTab : (tabParam ?? 0);
    if (initialTab >= 0 && initialTab < _navItems.length) {
      _index = initialTab;
    }
    tokenManager.setCurrentTab(_index);
    _pages = [
      DashboardPage(onNavigate: _changeTab),
      const CollectionsPage(),
      const BlindBoxesPage(),
      const UsersPage(),
      const SettingsPage(),
    ];
    _loadAdmin();
  }

  void _changeTab(int index) {
    if (index < 0 || index >= _navItems.length) return;
    if (_index != index) {
      setState(() => _index = index);
    }
    tokenManager.setCurrentTab(index);
    _syncUrlTab(index);
  }

  /// 将当前页签同步到地址栏，浏览器刷新后可停留在当前页面
  void _syncUrlTab(int index) {
    if (!kIsWeb) return;
    final uri = Uri.base;
    if (uri.queryParameters['tab'] == '$index') return;
    final query = Map<String, String>.from(uri.queryParameters);
    query['tab'] = '$index';
    SystemNavigator.routeInformationUpdated(
      uri: uri.replace(queryParameters: query),
      replace: true,
    );
  }

  Future<void> _loadAdmin() async {
    try {
      final admin = await adminApi.adminInfo();
      if (!mounted) return;
      setState(() => _admin = admin);
    } catch (_) {
      // 顶部信息加载失败不阻塞
    }
  }

  Future<void> _logout() async {
    final confirmed = await showConfirmDialog(
      context,
      title: '退出登录',
      content: '确定要退出管理后台吗？',
      confirmText: '退出',
      danger: true,
    );
    if (!confirmed) return;
    await adminApi.logout();
    await tokenManager.clear();
    Get.offAll(() => const LoginPage());
  }

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.of(context).padding.top;
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 1024;
        if (wide) {
          return Scaffold(
            backgroundColor: AppColors.background,
            body: Row(
              children: [
                _sidebar(width: 232),
                Expanded(
                  child: Column(
                    children: [
                      _topBar(showMenu: false, topInset: topInset),
                      Expanded(child: IndexedStack(index: _index, children: _pages)),
                    ],
                  ),
                ),
              ],
            ),
          );
        }
        return Scaffold(
          backgroundColor: AppColors.background,
          drawer: Drawer(
            width: 250,
            backgroundColor: AppColors.sidebar,
            child: _sidebar(width: 250, inDrawer: true),
          ),
          appBar: PreferredSize(
            preferredSize: Size.fromHeight(64 + topInset),
            child: _topBar(showMenu: true, topInset: topInset),
          ),
          body: IndexedStack(index: _index, children: _pages),
        );
      },
    );
  }

  Widget _sidebar({required double width, bool inDrawer = false}) {
    return Container(
      width: width,
      decoration: const BoxDecoration(gradient: AppColors.sidebarGradient),
      child: SafeArea(
        right: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
              child: Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(11),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(11),
                      child: Image.asset('assets/branding/curion_icon_512.png', fit: BoxFit.cover),
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Curion',
                          style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.w800, color: Colors.white),
                        ),
                        Text(
                          '运营管理后台',
                          style: TextStyle(fontSize: 9.5, color: Color(0xFF7E8AAE), letterSpacing: 0.8),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                '工作台',
                style: TextStyle(fontSize: 10, color: Colors.white.withValues(alpha: 0.35), letterSpacing: 1.4),
              ),
            ),
            const SizedBox(height: 8),
            ...List.generate(_navItems.length, (i) {
              final item = _navItems[i];
              final selected = i == _index;
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                child: InkWell(
                  borderRadius: BorderRadius.circular(9),
                  onTap: () {
                    _changeTab(i);
                    if (inDrawer) Navigator.pop(context);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
                    decoration: BoxDecoration(
                      color: selected ? Colors.white.withValues(alpha: 0.08) : Colors.transparent,
                      borderRadius: BorderRadius.circular(9),
                      border: Border.all(
                        color: selected ? Colors.white.withValues(alpha: 0.06) : Colors.transparent,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          selected ? item.$2 : item.$1,
                          size: 18,
                          color: selected ? const Color(0xFFA5B4FC) : const Color(0xFF7E8AAE),
                        ),
                        const SizedBox(width: 11),
                        Text(
                          item.$3,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                            color: selected ? Colors.white : const Color(0xFF9AA5C4),
                          ),
                        ),
                        if (selected) ...[
                          const Spacer(),
                          Container(
                            width: 5,
                            height: 5,
                            decoration: const BoxDecoration(
                              color: Color(0xFF818CF8),
                              shape: BoxShape.circle,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              );
            }),
            const Spacer(),
            Container(
              margin: const EdgeInsets.all(12),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(11),
                border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      gradient: AppColors.primaryGradient,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      _admin?.nickName.isNotEmpty == true ? _admin!.nickName[0] : 'A',
                      style: const TextStyle(fontSize: 14, color: Colors.white, fontWeight: FontWeight.w700),
                    ),
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _admin?.nickName ?? '管理员',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 12, color: Colors.white, fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 2),
                        const Text(
                          'ADMIN',
                          style: TextStyle(fontSize: 9, color: Color(0xFF7E8AAE), letterSpacing: 1),
                        ),
                      ],
                    ),
                  ),
                  InkWell(
                    onTap: _logout,
                    borderRadius: BorderRadius.circular(6),
                    child: const Padding(
                      padding: EdgeInsets.all(4),
                      child: Icon(Icons.logout_rounded, size: 17, color: Color(0xFF9AA5C4)),
                    ),
                  ),
                ],
              ),
            ),
            const Padding(
              padding: EdgeInsets.only(left: 20, bottom: 14),
              child: Text(
                'v1.0.0',
                style: TextStyle(fontSize: 9.5, color: Color(0xFF5B6688)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _topBar({required bool showMenu, double topInset = 0}) {
    final item = _navItems[_index];
    return Container(
      height: (showMenu ? 64 : 70) + topInset,
      padding: EdgeInsets.only(top: topInset, left: 18, right: 18),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          if (showMenu)
            Builder(
              builder: (context) => IconButton(
                onPressed: () => Scaffold.of(context).openDrawer(),
                icon: const Icon(Icons.menu_rounded, color: AppColors.text),
              ),
            ),
          if (!showMenu) ...[
            Text(
              item.$3,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.text),
            ),
            const SizedBox(width: 12),
            Container(width: 1, height: 16, color: AppColors.border),
            const SizedBox(width: 12),
            const Text(
              'Curion 管理控制台',
              style: TextStyle(fontSize: 11.5, color: AppColors.textLight),
            ),
          ],
          const Spacer(),
          ValueListenableBuilder<bool>(
            valueListenable: DemoMode.notifier,
            builder: (context, demo, _) {
              if (!demo) return const SizedBox.shrink();
              return Container(
                margin: const EdgeInsets.only(right: 10),
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.gold.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.gold.withValues(alpha: 0.3)),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.cloud_off_outlined, size: 12, color: AppColors.gold),
                    SizedBox(width: 5),
                    Text('演示模式', style: TextStyle(fontSize: 10, color: Color(0xFF92400E))),
                  ],
                ),
              );
            },
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.fieldBg,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.border),
            ),
            child: const Row(
              children: [
                Icon(Icons.calendar_today_outlined, size: 13, color: AppColors.textMuted),
                SizedBox(width: 6),
                Text(
                  '生产环境',
                  style: TextStyle(fontSize: 10.5, color: AppColors.textMuted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          CircleAvatar(
            radius: 16,
            backgroundColor: AppColors.primary.withValues(alpha: 0.1),
            child: Text(
              _admin?.nickName.isNotEmpty == true ? _admin!.nickName[0] : 'A',
              style: const TextStyle(fontSize: 12, color: AppColors.primary, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}
