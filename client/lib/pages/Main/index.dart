import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import '../BoxList/index.dart';
import '../CollectionList/index.dart';
import '../Home/index.dart';
import '../Mine/index.dart';
import '../Orders/index.dart';

class MainPage extends StatefulWidget {
  final int initialIndex;
  final int boxInitialTab;

  const MainPage({super.key, this.initialIndex = 0, this.boxInitialTab = 0});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int _index = 0;
  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    _pages = [
      const HomePage(),
      const CollectionListPage(),
      BoxListPage(initialTab: widget.boxInitialTab),
      const OrdersPage(),
      const MinePage(),
    ];
    final tab = int.tryParse(Uri.base.queryParameters['tab'] ?? '');
    if (widget.initialIndex > 0) {
      _index = widget.initialIndex;
    } else if (tab != null && tab >= 0 && tab < _tabs.length) {
      _index = tab;
    }
  }

  static const List<(IconData, IconData, String)> _tabs = [
    (Icons.home_outlined, Icons.home_rounded, '首页'),
    (Icons.grid_view_outlined, Icons.grid_view_rounded, '藏品'),
    (Icons.card_giftcard_outlined, Icons.card_giftcard_rounded, '盲盒'),
    (Icons.receipt_long_outlined, Icons.receipt_long_rounded, '订单'),
    (Icons.person_outline_rounded, Icons.person_rounded, '我的'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: IndexedStack(index: _index, children: _pages),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF0D101C),
          border: Border(top: BorderSide(color: Colors.white.withValues(alpha: 0.06))),
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha: 0.4), blurRadius: 24, offset: const Offset(0, -6)),
          ],
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 64,
            child: Row(
              children: List.generate(_tabs.length, (i) {
                final selected = i == _index;
                final tab = _tabs[i];
                return Expanded(
                  child: InkWell(
                    onTap: () => setState(() => _index = i),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          selected ? tab.$2 : tab.$1,
                          size: 22,
                          color: selected ? AppColors.accent : AppColors.textMuted,
                        ),
                        const SizedBox(height: 3),
                        Text(
                          tab.$3,
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
                            color: selected ? AppColors.accent : AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}
