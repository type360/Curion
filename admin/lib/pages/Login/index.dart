import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../api/admin_api.dart';
import '../../constants/index.dart';
import '../../stores/TokenManager.dart';
import '../../theme/app_theme.dart';
import '../../utils/DioRequest.dart';
import '../../utils/ToastUtils.dart';
import '../Shell/index.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _phoneController = TextEditingController(text: GlobalConstants.DEMO_PHONE);
  final _passwordController = TextEditingController(text: GlobalConstants.DEMO_PASSWORD);
  bool _loading = false;
  bool _obscure = true;

  @override
  void dispose() {
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    final phone = _phoneController.text.trim();
    final password = _passwordController.text.trim();
    if (phone.isEmpty || password.isEmpty) {
      ToastUtils.showError('请输入手机号和密码');
      return;
    }
    setState(() => _loading = true);
    try {
      final session = await adminApi.login(phone, password);
      await tokenManager.setToken(session.token, userId: session.userId);
      await tokenManager.setCurrentTab(0);
      if (!mounted) return;
      Get.offAll(() => const ShellPage());
    } catch (e) {
      ToastUtils.showError(e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _demoLogin() async {
    await DemoMode.setEnabled(true);
    await tokenManager.setToken('demo-admin-token', userId: '36');
    await tokenManager.setCurrentTab(0);
    if (!mounted) return;
    Get.offAll(() => const ShellPage());
  }

  Future<void> _editServer() async {
    final controller = TextEditingController(text: GlobalConstants.baseUrl);
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        title: const Text('服务地址', style: TextStyle(fontSize: 16)),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(hintText: 'http://改成你自己的服务器IP:9001'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('取消')),
          TextButton(
            onPressed: () async {
              final url = controller.text.trim();
              if (url.isNotEmpty) {
                await tokenManager.setBaseUrl(url);
                dioRequest.refreshBaseUrl();
              }
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('保存'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= 900;
          if (!wide) {
            return _mobileLayout();
          }
          return Row(
            children: [
              Expanded(flex: 5, child: _brandPanel()),
              Expanded(flex: 4, child: Center(child: _formCard())),
            ],
          );
        },
      ),
    );
  }

  Widget _brandPanel() {
    return Container(
      decoration: const BoxDecoration(gradient: AppColors.sidebarGradient),
      padding: const EdgeInsets.all(56),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(13),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(13),
                  child: Image.asset('assets/branding/curion_icon_512.png', fit: BoxFit.cover),
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                'Curion',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: Colors.white),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(5),
                ),
                child: const Text('ADMIN', style: TextStyle(fontSize: 9, color: Colors.white70, letterSpacing: 1)),
              ),
            ],
          ),
          const Spacer(),
          const Text(
            '数字藏品\n运营管理平台',
            style: TextStyle(fontSize: 42, height: 1.25, fontWeight: FontWeight.w800, color: Colors.white),
          ),
          const SizedBox(height: 18),
          const Text(
            '藏品发行 · 库存管理 · 空投投放 · 盲盒运营 · 用户治理，一站式完成 NFT 业务全流程管理。',
            style: TextStyle(fontSize: 13.5, height: 1.8, color: Color(0xFF9AA5C4)),
          ),
          const SizedBox(height: 36),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _feature(Icons.layers_outlined, '藏品管理'),
              _feature(Icons.card_giftcard_outlined, '盲盒运营'),
              _feature(Icons.people_outline, '用户治理'),
              _feature(Icons.insights_outlined, '数据看板'),
            ],
          ),
          const Spacer(),
          const Text(
            'Curion Admin v1.0.0 · Spring Cloud 微服务后端',
            style: TextStyle(fontSize: 11, color: Color(0xFF6B7699)),
          ),
        ],
      ),
    );
  }

  Widget _feature(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: const Color(0xFF8B9BFF)),
          const SizedBox(width: 7),
          Text(text, style: const TextStyle(fontSize: 11.5, color: Color(0xFFC9D1E8))),
        ],
      ),
    );
  }

  Widget _mobileLayout() {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const SizedBox(height: 20),
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.asset('assets/branding/curion_icon_512.png', fit: BoxFit.cover),
              ),
            ),
            const SizedBox(height: 14),
            const Text('Curion Admin', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            const Text('数字藏品运营管理平台', style: TextStyle(fontSize: 12, color: AppColors.textMuted)),
            const SizedBox(height: 26),
            _formCard(),
          ],
        ),
      ),
    );
  }

  Widget _formCard() {
    return Container(
      width: 400,
      margin: const EdgeInsets.all(24),
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.08),
            blurRadius: 40,
            offset: const Offset(0, 18),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  '管理员登录',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
                ),
              ),
              IconButton(
                onPressed: _editServer,
                icon: const Icon(Icons.dns_outlined, size: 19, color: AppColors.textLight),
                tooltip: '服务地址',
              ),
            ],
          ),
          const SizedBox(height: 4),
          const Text(
            '仅限后台管理员账号登录',
            style: TextStyle(fontSize: 12, color: AppColors.textMuted),
          ),
          const SizedBox(height: 26),
          const _FieldLabel('手机号'),
          const SizedBox(height: 8),
          TextField(
            controller: _phoneController,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(
              hintText: '请输入管理员手机号',
              prefixIcon: Icon(Icons.smartphone_outlined, size: 18, color: AppColors.textLight),
            ),
          ),
          const SizedBox(height: 16),
          const _FieldLabel('密码'),
          const SizedBox(height: 8),
          TextField(
            controller: _passwordController,
            obscureText: _obscure,
            decoration: InputDecoration(
              hintText: '请输入密码',
              prefixIcon: const Icon(Icons.lock_outline_rounded, size: 18, color: AppColors.textLight),
              suffixIcon: IconButton(
                onPressed: () => setState(() => _obscure = !_obscure),
                icon: Icon(
                  _obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                  size: 18,
                  color: AppColors.textLight,
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 46,
            child: ElevatedButton(
              onPressed: _loading ? null : _login,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: _loading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : const Text('登 录', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
            ),
          ),
          const SizedBox(height: 10),
          Center(
            child: TextButton(
              onPressed: _demoLogin,
              child: const Text('离线演示后台 →', style: TextStyle(fontSize: 12, color: AppColors.textMuted)),
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.fieldBg,
              borderRadius: BorderRadius.circular(9),
            ),
            child: const Row(
              children: [
                Icon(Icons.info_outline, size: 15, color: AppColors.textLight),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '初始化管理员账号：13333333333 / 13333333333',
                    style: TextStyle(fontSize: 10.5, color: AppColors.textMuted),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String text;

  const _FieldLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: AppColors.text),
    );
  }
}
