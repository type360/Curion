import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../api/auth_api.dart';
import '../../components/ui.dart';
import '../../constants/index.dart';
import '../../stores/TokenManager.dart';
import '../../stores/UserController.dart';
import '../../theme/app_theme.dart';
import '../../utils/DioRequest.dart';
import '../../utils/ToastUtils.dart';
import '../Main/index.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _phoneController = TextEditingController(text: '13800138000');
  final TextEditingController _captchaController = TextEditingController(text: GlobalConstants.DEMO_CAPTCHA);
  final TextEditingController _inviteController = TextEditingController();

  bool _loading = false;
  int _countdown = 0;
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    _phoneController.dispose();
    _captchaController.dispose();
    _inviteController.dispose();
    super.dispose();
  }

  Future<void> _sendCaptcha() async {
    if (_countdown > 0) return;
    final phone = _phoneController.text.trim();
    if (phone.length != 11) {
      ToastUtils.showError('请输入 11 位手机号');
      return;
    }
    try {
      await authApi.sendCaptcha(phone);
      ToastUtils.showSuccess(DemoMode.enabled ? '演示模式验证码固定为 8888' : '验证码已发送');
      setState(() => _countdown = 60);
      _timer?.cancel();
      _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (!mounted) return;
        setState(() {
          _countdown--;
          if (_countdown <= 0) timer.cancel();
        });
      });
    } catch (e) {
      ToastUtils.showError(e.toString());
    }
  }

  Future<void> _login() async {
    final phone = _phoneController.text.trim();
    final captcha = _captchaController.text.trim();
    if (phone.length != 11) {
      ToastUtils.showError('请输入正确的手机号');
      return;
    }
    if (captcha.isEmpty) {
      ToastUtils.showError('请输入验证码');
      return;
    }
    setState(() => _loading = true);
    try {
      final result = await authApi.login(
        telephone: phone,
        captcha: captcha,
        inviteCode: _inviteController.text.trim(),
      );
      await tokenManager.setToken(result.token, userId: result.userId);
      await Get.find<UserController>().load(force: true);
      if (!mounted) return;
      Get.offAll(() => const MainPage());
    } catch (e) {
      ToastUtils.showError(e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _enterDemo() async {
    await DemoMode.setEnabled(true);
    await tokenManager.setToken('demo-token', userId: '29');
    await Get.find<UserController>().load(force: true);
    if (!mounted) return;
    Get.offAll(() => const MainPage());
  }

  Future<void> _editServer() async {
    final controller = TextEditingController(text: GlobalConstants.baseUrl);
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surfaceHigh,
        title: const Text('服务地址', style: TextStyle(fontSize: 16)),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(hintText: 'http://改成你自己的服务器IP:8081'),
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
      body: Stack(
        children: [
          const Positioned.fill(
            child: DecoratedBox(decoration: BoxDecoration(gradient: AppColors.pageGradient)),
          ),
          Positioned(
            top: -90,
            right: -70,
            child: _glow(AppColors.primary.withValues(alpha: 0.35), 260),
          ),
          Positioned(
            bottom: -120,
            left: -80,
            child: _glow(AppColors.accent.withValues(alpha: 0.18), 300),
          ),
          SafeArea(
            child: Stack(
              children: [
                Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 76,
                          height: 76,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.primary.withValues(alpha: 0.45),
                                blurRadius: 32,
                                offset: const Offset(0, 12),
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(24),
                            child: Image.asset('assets/branding/curion_icon_512.png', fit: BoxFit.cover),
                          ),
                        ),
                        const SizedBox(height: 22),
                        const Text(
                          'Curion',
                          style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900, letterSpacing: 1.2),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          '发现、收藏、拥有属于你的数字艺术品',
                          style: TextStyle(fontSize: 12.5, color: AppColors.textMuted),
                        ),
                        const SizedBox(height: 34),
                        GlassCard(
                          padding: const EdgeInsets.fromLTRB(20, 24, 20, 22),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                '手机号登录',
                                style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
                              ),
                              const SizedBox(height: 4),
                              const Text(
                                '未注册的手机号将自动创建账户',
                                style: TextStyle(fontSize: 11.5, color: AppColors.textMuted),
                              ),
                              const SizedBox(height: 22),
                              TextField(
                                controller: _phoneController,
                                keyboardType: TextInputType.phone,
                                maxLength: 11,
                                decoration: const InputDecoration(
                                  counterText: '',
                                  prefixIcon: Icon(Icons.smartphone, size: 19, color: AppColors.textMuted),
                                  hintText: '请输入手机号',
                                ),
                              ),
                              const SizedBox(height: 14),
                              Row(
                                children: [
                                  Expanded(
                                    child: TextField(
                                      controller: _captchaController,
                                      keyboardType: TextInputType.number,
                                      maxLength: 6,
                                      decoration: const InputDecoration(
                                        counterText: '',
                                        prefixIcon: Icon(Icons.shield_outlined, size: 19, color: AppColors.textMuted),
                                        hintText: '短信验证码',
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  SizedBox(
                                    width: 108,
                                    height: 54,
                                    child: OutlinedButton(
                                      onPressed: _countdown > 0 ? null : _sendCaptcha,
                                      style: OutlinedButton.styleFrom(
                                        side: const BorderSide(color: AppColors.primary),
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                                      ),
                                      child: Text(
                                        _countdown > 0 ? '${_countdown}s' : '获取验证码',
                                        style: const TextStyle(fontSize: 12.5, color: AppColors.primarySoft),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14),
                              TextField(
                                controller: _inviteController,
                                decoration: const InputDecoration(
                                  prefixIcon: Icon(Icons.card_giftcard, size: 19, color: AppColors.textMuted),
                                  hintText: '邀请码（选填）',
                                ),
                              ),
                              const SizedBox(height: 20),
                              GradientButton(
                                text: '登录 / 注册',
                                loading: _loading,
                                onPressed: _login,
                              ),
                              const SizedBox(height: 12),
                              Center(
                                child: TextButton(
                                  onPressed: _enterDemo,
                                  child: const Text(
                                    '离线演示体验 →',
                                    style: TextStyle(fontSize: 12.5, color: AppColors.textMuted),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                        const Text(
                          '测试环境验证码：8888',
                          style: TextStyle(fontSize: 11.5, color: AppColors.textMuted),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          '登录即代表同意《用户协议》与《隐私政策》',
                          style: TextStyle(fontSize: 10.5, color: AppColors.textMuted),
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  top: 8,
                  right: 12,
                  child: IconButton(
                    onPressed: _editServer,
                    icon: const Icon(Icons.dns_outlined, size: 20, color: AppColors.textMuted),
                    tooltip: '服务地址',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _glow(Color color, double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(colors: [color, color.withValues(alpha: 0)]),
      ),
    );
  }
}
