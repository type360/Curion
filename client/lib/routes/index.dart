import 'package:flutter/material.dart';

import '../pages/Login/index.dart';
import '../pages/Main/index.dart';

class AppRoutes {
  static const String root = '/';
  static const String login = '/login';
}

Map<String, WidgetBuilder> getRootRoutes() {
  return {
    AppRoutes.root: (_) => const MainPage(),
    AppRoutes.login: (_) => const LoginPage(),
  };
}
