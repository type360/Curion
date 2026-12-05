import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'components/app_refresh.dart';
import 'pages/Main/index.dart';
import 'pages/Login/index.dart';
import 'stores/TokenManager.dart';
import 'stores/UserController.dart';
import 'theme/app_theme.dart';
import 'utils/DioRequest.dart';
import 'utils/ToastUtils.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await tokenManager.init();
  DemoMode.init(tokenManager.demo);
  // 演示深链：直接以演示账号进入主界面，便于离线验收
  final demoRequested = Uri.base.queryParameters['demo'] == '1';
  if (demoRequested && tokenManager.token.isEmpty) {
    await DemoMode.setEnabled(true);
    await tokenManager.setToken('demo-token', userId: '29');
  }
  if (demoRequested) {
    // 只生效一次，避免刷新页面时被地址栏参数反复强制进入演示模式
    DemoMode.clearDemoUrlParam();
  }
  Get.put(UserController());
  runApp(const CurionClientApp());
}

class CurionClientApp extends StatelessWidget {
  const CurionClientApp({super.key});

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<UserController>()) {
      Get.put(UserController());
    }
    return GetMaterialApp(
      title: 'Curion 数字藏品',
      debugShowCheckedModeBanner: false,
      navigatorKey: navigatorKey,
      theme: buildAppTheme(),
      themeMode: ThemeMode.dark,
      scrollBehavior: const AppScrollBehavior(),
      initialRoute: '/',
      routes: {
        '/': (_) => const _RootGate(),
        '/login': (_) => const LoginPage(),
      },
      unknownRoute: GetPage(name: '/login', page: () => const LoginPage()),
      builder: (context, child) {
        return LayoutBuilder(
          builder: (context, constraints) {
            // 宽屏使用居中手机视口，保证 Web 端展示效果
            if (constraints.maxWidth > 720) {
              return Container(
                color: const Color(0xFF05060B),
                alignment: Alignment.center,
                child: Container(
                  width: 430,
                  height: constraints.maxHeight,
                  clipBehavior: Clip.hardEdge,
                  decoration: BoxDecoration(
                    boxShadow: [
                      BoxShadow(color: Colors.black.withValues(alpha: 0.6), blurRadius: 60),
                    ],
                  ),
                  child: child,
                ),
              );
            }
            return child!;
          },
        );
      },
    );
  }
}

class _RootGate extends StatelessWidget {
  const _RootGate();

  @override
  Widget build(BuildContext context) {
    return tokenManager.token.isEmpty ? const LoginPage() : const MainPage();
  }
}
