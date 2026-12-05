import 'package:flutter/material.dart';

import '../../api/admin_api.dart';
import '../../components/ui.dart';
import '../../constants/index.dart';
import '../../stores/TokenManager.dart';
import '../../theme/app_theme.dart';
import '../../utils/DioRequest.dart';
import '../../utils/Formatters.dart';
import '../../utils/ToastUtils.dart';
import '../../viewmodels/models.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  late final TextEditingController _urlController =
      TextEditingController(text: GlobalConstants.baseUrl);
  AdminUser? _admin;
  String _status = '未检测';

  @override
  void initState() {
    super.initState();
    _loadAdmin();
  }

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  Future<void> _loadAdmin() async {
    try {
      final admin = await adminApi.adminInfo();
      if (mounted) setState(() => _admin = admin);
    } catch (_) {
      // 忽略
    }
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
    LoadingDialog.show('正在连接管理服务...');
    try {
      await dioRequest.getRaw(
        HttpConstants.collectionList,
        params: {'state': 'SUCCEED', 'pageSize': 1, 'currentPage': 1},
      );
      LoadingDialog.hide();
      if (!mounted) return;
      setState(() => _status = '连接成功');
      ToastUtils.showSuccess('管理服务连接成功');
      _loadAdmin();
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
    return SingleChildScrollView(
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const PageHeader(
            title: '系统设置',
            subtitle: '配置后端管理服务地址，查看当前运行环境与接口信息',
          ),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              final wide = constraints.maxWidth >= 900;
              final left = Column(
                children: [
                  _apiCard(),
                  const SizedBox(height: 16),
                  _demoCard(),
                  const SizedBox(height: 16),
                  _accountCard(),
                ],
              );
              final right = Column(
                children: [
                  _environmentCard(),
                  const SizedBox(height: 16),
                  _endpointsCard(),
                  const SizedBox(height: 16),
                  _aboutCard(),
                ],
              );
              if (wide) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 6, child: left),
                    const SizedBox(width: 16),
                    Expanded(flex: 5, child: right),
                  ],
                );
              }
              return Column(
                children: [
                  left,
                  const SizedBox(height: 16),
                  right,
                ],
              );
            },
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _apiCard() {
    return AdminCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.dns_outlined, size: 19, color: AppColors.primary),
              ),
              const SizedBox(width: 11),
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('管理服务地址', style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700)),
                  SizedBox(height: 2),
                  Text(
                    'curion-admin 服务，默认端口 9001',
                    style: TextStyle(fontSize: 10.5, color: AppColors.textLight),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 18),
          TextField(
            controller: _urlController,
            keyboardType: TextInputType.url,
            decoration: const InputDecoration(
              hintText: 'http://改成你自己的服务器IP:9001',
              prefixIcon: Icon(Icons.link_rounded, size: 18, color: AppColors.textLight),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              PrimaryButton(
                text: '保存并重连',
                icon: Icons.sync_rounded,
                onPressed: _saveAndReconnect,
              ),
              const SizedBox(width: 12),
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
                              : AppColors.textLight,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    _status,
                    style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.fieldBg,
              borderRadius: BorderRadius.circular(9),
            ),
            child: const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.info_outline, size: 15, color: AppColors.textLight),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '管理端直接访问 curion-admin（9001）。用户端则通过网关 8081 访问 auth 与 business 服务。',
                    style: TextStyle(fontSize: 10.5, color: AppColors.textMuted, height: 1.6),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _demoCard() {
    return AdminCard(
      padding: const EdgeInsets.fromLTRB(18, 8, 12, 8),
      child: Row(
        children: [
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('演示模式', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                SizedBox(height: 4),
                Text(
                  '后端不可用时使用内置演示数据浏览与操作界面',
                  style: TextStyle(fontSize: 10.5, color: AppColors.textLight),
                ),
              ],
            ),
          ),
          ValueListenableBuilder<bool>(
            valueListenable: DemoMode.notifier,
            builder: (context, enabled, _) => Switch(
              value: enabled,
              onChanged: (value) async {
                await DemoMode.setEnabled(value);
                if (!mounted) return;
                setState(() {});
                ToastUtils.show(value ? '已开启演示模式' : '已关闭演示模式，重新进入页面后加载真实数据');
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _accountCard() {
    return AdminCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('当前账号', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
          const SizedBox(height: 14),
          Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                child: Text(
                  _admin?.nickName.isNotEmpty == true ? _admin!.nickName[0] : 'A',
                  style: const TextStyle(fontSize: 16, color: AppColors.primary, fontWeight: FontWeight.w700),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _admin?.nickName ?? '管理员',
                      style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      _admin == null ? '--' : '${_admin!.roleLabel} · ${Formatters.maskPhone(_admin!.telephone)}',
                      style: const TextStyle(fontSize: 10.5, color: AppColors.textLight),
                    ),
                  ],
                ),
              ),
              StatusBadge(label: _admin?.roleLabel ?? 'ADMIN', color: AppColors.primary),
            ],
          ),
          const Divider(height: 26),
          _infoRow('用户 ID', _admin?.userId ?? '--'),
          _infoRow('账号状态', _admin?.stateLabel ?? '--'),
          _infoRow('注册时间', Formatters.dateTime(_admin?.createTime)),
        ],
      ),
    );
  }

  Widget _environmentCard() {
    return AdminCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('运行环境', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
          const SizedBox(height: 14),
          _envRow(Icons.person_outline, '登录用户 ID', tokenManager.userId.isEmpty ? '--' : tokenManager.userId),
          _envRow(Icons.vpn_key_outlined, '认证方式', 'Sa-Token（Header: satoken）'),
          _envRow(Icons.cloud_outlined, '服务地址', GlobalConstants.baseUrl),
          _envRow(Icons.apps_rounded, '客户端', 'Flutter Web / Android'),
        ],
      ),
    );
  }

  Widget _endpointsCard() {
    return AdminCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('管理接口清单', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          _endpoint('管理员登录', 'POST /admin/user/login'),
          _endpoint('用户列表', 'GET /admin/user/userList'),
          _endpoint('冻结/解冻', 'POST /admin/user/freeze|unfreeze'),
          _endpoint('藏品列表', 'GET /admin/collection/collectionList'),
          _endpoint('创建藏品', 'POST /admin/collection/createCollection'),
          _endpoint('库存/价格', 'POST /admin/collection/modifyInventory|modifyPrice'),
          _endpoint('藏品空投', 'POST /admin/collection/airDrop'),
          _endpoint('盲盒列表', 'GET /admin/box/blindBoxList'),
          _endpoint('创建盲盒', 'POST /admin/box/createBlindBox'),
        ],
      ),
    );
  }

  Widget _aboutCard() {
    return AdminCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('关于 Curion Admin', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          const Text(
            'Curion 数字藏品管理端，基于 Flutter 构建，提供数据看板、藏品发行、库存与价格调整、'
            '空投投放、盲盒配置、用户治理等运营能力，与 Spring Cloud 后端管理服务对接。',
            style: TextStyle(fontSize: 11.5, height: 1.8, color: AppColors.textMuted),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.07),
                  borderRadius: BorderRadius.circular(5),
                ),
                child: const Text('v1.0.0', style: TextStyle(fontSize: 10, color: AppColors.primary)),
              ),
              const SizedBox(width: 8),
              const Text(
                'Spring Cloud Alibaba · MySQL · Redis · RocketMQ',
                style: TextStyle(fontSize: 10, color: AppColors.textLight),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          SizedBox(
            width: 80,
            child: Text(label, style: const TextStyle(fontSize: 11.5, color: AppColors.textMuted)),
          ),
          Expanded(
            child: Text(value, style: const TextStyle(fontSize: 11.5, color: AppColors.text)),
          ),
        ],
      ),
    );
  }

  Widget _envRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          Icon(icon, size: 16, color: AppColors.textLight),
          const SizedBox(width: 9),
          SizedBox(
            width: 88,
            child: Text(label, style: const TextStyle(fontSize: 11.5, color: AppColors.textMuted)),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 11.5, color: AppColors.text),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _endpoint(String name, String path) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 92,
            child: Text(name, style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
          ),
          Expanded(
            child: Text(
              path,
              style: const TextStyle(
                fontSize: 10.5,
                color: AppColors.text,
                fontFamily: 'monospace',
              ),
            ),
          ),
        ],
      ),
    );
  }
}
