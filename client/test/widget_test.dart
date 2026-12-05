import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:curion_client/components/app_refresh.dart';
import 'package:curion_client/main.dart';
import 'package:curion_client/theme/app_theme.dart';

void main() {
  testWidgets('登录页可正常渲染', (WidgetTester tester) async {
    await tester.pumpWidget(const CurionClientApp());
    await tester.pump();
    expect(find.text('Curion'), findsWidgets);
  });

  testWidgets('下拉刷新显示缓冲圈与提示', (WidgetTester tester) async {
    final completer = Completer<void>();
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(
          body: AppRefresh(
            onRefresh: () => completer.future,
            slivers: const [
              SliverFillRemaining(
                hasScrollBody: false,
                child: Center(child: Text('内容')),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pump();

    await tester.drag(find.byType(CustomScrollView), const Offset(0, 150));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('正在刷新'), findsOneWidget);

    completer.complete();
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
