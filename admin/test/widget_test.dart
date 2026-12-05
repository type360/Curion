import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:curion_admin/main.dart';
import 'package:curion_admin/pages/BlindBoxes/index.dart';
import 'package:curion_admin/pages/Collections/index.dart';
import 'package:curion_admin/pages/Users/index.dart';
import 'package:curion_admin/theme/app_theme.dart';
import 'package:curion_admin/utils/DioRequest.dart';
import 'package:curion_admin/utils/ToastUtils.dart';

void main() {
  testWidgets('管理端登录页可正常渲染', (WidgetTester tester) async {
    await tester.pumpWidget(const CurionAdminApp());
    await tester.pump();
    expect(find.text('Curion Admin'), findsWidgets);
  });

  testWidgets('藏品管理宽屏表格布局无溢出', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    DemoMode.init(true);

    await tester.pumpWidget(
      MaterialApp(
        theme: buildAdminTheme(),
        home: const Scaffold(body: CollectionsPage()),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('藏品信息'), findsOneWidget);
    expect(find.text('操作'), findsWidgets);
    expect(find.text('Founders Pirate'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('盲盒管理宽屏表格布局无溢出', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    DemoMode.init(true);

    await tester.pumpWidget(
      MaterialApp(
        theme: buildAdminTheme(),
        home: const Scaffold(body: BlindBoxesPage()),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('盲盒信息'), findsOneWidget);
    expect(find.text('预约信息'), findsOneWidget);
    expect(find.text('漫威超级英雄盲盒'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('用户管理宽屏表格布局无溢出', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    DemoMode.init(true);

    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: navigatorKey,
        theme: buildAdminTheme(),
        home: const Scaffold(body: UsersPage()),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('用户信息'), findsOneWidget);
    expect(find.text('注册时间'), findsOneWidget);
    expect(find.text('平台管理员'), findsWidgets);

    await tester.tap(find.byTooltip('查看详情').first);
    await tester.pumpAndSettle();
    expect(find.text('账号信息'), findsOneWidget);
    expect(find.text('链上地址'), findsOneWidget);

    await tester.tap(find.text('关闭'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('刷新'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 150));
    expect(find.text('用户列表已刷新'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    expect(tester.takeException(), isNull);
  });
}
