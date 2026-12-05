import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../components/ui.dart';
import '../../constants/index.dart';
import '../../stores/TokenManager.dart';
import '../../theme/app_theme.dart';
import '../../utils/DioRequest.dart';
import '../../utils/ToastUtils.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  late final TextEditingController _urlController =
      TextEditingController(text: GlobalConstants.baseUrl);
  String _status = '未检测';

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  Future<void> _saveAndReconnect() async {
    final url = _urlController.text.trim();
    if (!url.startsWith('http://') && !url.startsWith('https://')) {
      ToastUtils.showError('地址需以 http:// 或 https:// 开头');
      return;
    }
    await tokenManager.setBaseUrl(url);
    dioRequest.refreshBaseUrl();
    await DemoMode.setEnabled(false);
    LoadingDialog.show('正在连接...');
    try {
      await dioRequest.getRaw(
        HttpConstants.collectionList,
        params: {'state': 'SUCCEED', 'pageSize': 1, 'currentPage': 1},
      );
      LoadingDialog.hide();
      if (!mounted) return;
      setState(() => _status = '连接成功');
      ToastUtils.showSuccess('后端连接成功，已关闭演示模式');
    } catch (e) {
      await DemoMode.setEnabled(true);
      LoadingDialog.hide();
      if (!mounted) return;
      setState(() => _status = '连接失败');
      ToastUtils.showError('连接失败：${e.toString()}');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
          children: [
            Row(
              children: [
                IconButton(
                  onPressed: () => Get.back(),
                  icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
                ),
                const Text('服务设置', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
              ],
            ),
            const SizedBox(height: 10),
            GlassCard(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('API 服务地址', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 6),
                  const Text(
                    '用户端默认通过网关访问后端（Spring Cloud Gateway，端口 8081）',
                    style: TextStyle(fontSize: 10.5, color: AppColors.textMuted, height: 1.6),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: _urlController,
                    keyboardType: TextInputType.url,
                    decoration: const InputDecoration(
                      hintText: 'http://改成你自己的服务器IP:8081',
                      prefixIcon: Icon(Icons.link_rounded, size: 19, color: AppColors.textMuted),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: GradientButton(
                          text: '保存并重连',
                          icon: Icons.sync_rounded,
                          onPressed: _saveAndReconnect,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _status == '连接成功'
                              ? AppColors.success
                              : _status == '连接失败'
                                  ? AppColors.danger
                                  : AppColors.textMuted,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '当前状态：$_status',
                        style: const TextStyle(fontSize: 11.5, color: AppColors.textMuted),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            GlassCard(
              padding: const EdgeInsets.fromLTRB(18, 8, 12, 8),
              child: Row(
                children: [
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('演示模式', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
                        SizedBox(height: 4),
                        Text(
                          '后端不可用时使用内置演示数据',
                          style: TextStyle(fontSize: 10.5, color: AppColors.textMuted),
                        ),
                      ],
                    ),
                  ),
                  ValueListenableBuilder<bool>(
                    valueListenable: DemoMode.notifier,
                    builder: (context, enabled, _) => Switch(
                      value: enabled,
                      onChanged: (value) async {
                        final wasEnabled = DemoMode.enabled;
                        await DemoMode.setEnabled(value);
                        if (!mounted) return;
                        setState(() {});
                        if (wasEnabled && !value) {
                          ToastUtils.show('已关闭演示模式，请刷新页面加载真实数据');
                        }
                      },
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            GlassCard(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('接口说明', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 10),
                  KeyValueRow('登录', 'POST /auth/login'),
                  KeyValueRow('藏品列表', 'GET /collection/collectionList'),
                  KeyValueRow('下单', 'POST /trade/normalBuy'),
                  KeyValueRow('支付', 'POST /trade/pay'),
                  KeyValueRow('订单', 'GET /order/orderList'),
                  KeyValueRow('盲盒', 'GET /box/boxList'),
                  KeyValueRow('鉴权方式', 'Header: satoken'),
                ],
              ),
            ),
            const SizedBox(height: 14),
            GlassCard(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text('关于 Curion', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
                  SizedBox(height: 10),
                  Text(
                    'Curion 数字藏品客户端，基于 Flutter 构建，支持 Android 与 Web。'
                    '界面遵循项目统一的深色霓虹视觉风格，提供藏品浏览、预约、购买、盲盒、订单与邀请等完整能力。',
                    style: TextStyle(fontSize: 11.5, height: 1.8, color: AppColors.textMuted),
                  ),
                  SizedBox(height: 8),
                  Text(
                    '版本 1.0.0',
                    style: TextStyle(fontSize: 10.5, color: AppColors.textMuted),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
