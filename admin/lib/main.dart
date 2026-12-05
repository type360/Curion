import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'pages/Login/index.dart';
import 'pages/Shell/index.dart';
import 'stores/TokenManager.dart';
import 'theme/app_theme.dart';
import 'utils/DioRequest.dart';
import 'utils/ToastUtils.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await tokenManager.init();
  DemoMode.init(tokenManager.demo);
  // 演示深链：直接以演示管理员进入后台，便于离线验收
  final demoRequested = Uri.base.queryParameters['demo'] == '1';
  if (demoRequested && tokenManager.token.isEmpty) {
    await DemoMode.setEnabled(true);
    await tokenManager.setToken('demo-admin-token', userId: '36');
  }
  if (demoRequested) {
    // 只生效一次，避免刷新页面时被地址栏参数反复强制进入演示模式
    DemoMode.clearDemoUrlParam();
  }
  runApp(const CurionAdminApp());
}

class CurionAdminApp extends StatelessWidget {
  const CurionAdminApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Curion Admin',
      debugShowCheckedModeBanner: false,
      navigatorKey: navigatorKey,
      theme: buildAdminTheme(),
      initialRoute: '/',
      routes: {
        '/': (_) => const _RootGate(),
        '/login': (_) => const LoginPage(),
      },
      unknownRoute: GetPage(name: '/login', page: () => const LoginPage()),
    );
  }
}

class _RootGate extends StatelessWidget {
  const _RootGate();

  @override
  Widget build(BuildContext context) {
    return tokenManager.token.isEmpty ? const LoginPage() : const ShellPage();
  }
}
