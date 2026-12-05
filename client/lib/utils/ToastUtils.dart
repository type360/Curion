import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'Formatters.dart';

class ToastUtils {
  static bool _visible = false;

  static void showError(String message) => show(message, color: AppColors.danger);

  static void showSuccess(String message) => show(message, color: AppColors.success);

  static void show(String message, {Color? color}) {
    final context = _rootContext;
    if (context == null || _visible) return;
    _visible = true;
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    final controller = messenger.showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              color == AppColors.danger ? Icons.error_outline : Icons.check_circle_outline,
              color: color ?? AppColors.accent,
              size: 18,
            ),
            const SizedBox(width: 10),
            Expanded(child: Text(message)),
          ],
        ),
        duration: const Duration(seconds: 2),
      ),
    );
    controller.closed.whenComplete(() => _visible = false);
  }

  static BuildContext? get _rootContext {
    final context = navigatorKey.currentContext;
    return context;
  }
}

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

class LoadingDialog {
  static bool _showing = false;

  static void show([String message = '加载中...']) {
    final context = navigatorKey.currentContext;
    if (context == null || _showing) return;
    _showing = true;
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => PopScope(
        canPop: false,
        child: Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 22),
            decoration: BoxDecoration(
              color: AppColors.surfaceHigh,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(
                  width: 26,
                  height: 26,
                  child: CircularProgressIndicator(strokeWidth: 2.4, color: AppColors.accent),
                ),
                const SizedBox(height: 14),
                Text(message, style: const TextStyle(color: AppColors.textMuted, fontSize: 13)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static void hide() {
    if (!_showing) return;
    _showing = false;
    final context = navigatorKey.currentContext;
    if (context != null && Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
  }
}

String greetingText() {
  final hour = DateTime.now().hour;
  if (hour < 6) return '夜深了，藏家';
  if (hour < 12) return '早上好，藏家';
  if (hour < 18) return '下午好，藏家';
  return '晚上好，藏家';
}

String todayText() => Formatters.date(DateTime.now());
