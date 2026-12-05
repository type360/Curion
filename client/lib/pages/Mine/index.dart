import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../api/auth_api.dart';
import '../../api/collection_api.dart';
import '../../api/user_api.dart';
import '../../components/app_refresh.dart';
import '../../components/ui.dart';
import '../../stores/TokenManager.dart';
import '../../stores/UserController.dart';
import '../../theme/app_theme.dart';
import '../../utils/DioRequest.dart';
import '../../utils/Formatters.dart';
import '../../utils/ToastUtils.dart';
import '../HeldCollections/index.dart';
import '../Invite/index.dart';
import '../Login/index.dart';
import '../Settings/index.dart';

class MinePage extends StatefulWidget {
  const MinePage({super.key});

  @override
  State<MinePage> createState() => _MinePageState();
}

class _MinePageState extends State<MinePage> {
  int _heldCount = 0;
  int _score = 0;
  int _rank = 0;

  @override
  void initState() {
    super.initState();
    final controller = Get.find<UserController>();
    if (controller.user.value == null) {
      controller.load(force: true);
    }
    _loadStats();
  }

  Future<void> _loadStats() async {
    try {
      final count = await collectionApi.heldCollectionCount();
      final score = await userApi.myScore();
      final rank = await userApi.myRank();
      if (!mounted) return;
      setState(() {
        _heldCount = count;
        _score = score;
        _rank = rank;
      });
    } catch (_) {
      // 统计失败不阻塞页面
    }
  }

  Future<void> _retry() async {
    await DemoMode.setEnabled(false);
    await Get.find<UserController>().load(force: true);
    await _loadStats();
  }

  Future<void> _editNickName() async {
    final controller = TextEditingController(text: Get.find<UserController>().user.value?.nickName ?? '');
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surfaceHigh,
        title: const Text('修改昵称', style: TextStyle(fontSize: 16)),
        content: TextField(
          controller: controller,
          maxLength: 20,
          decoration: const InputDecoration(hintText: '请输入新的昵称'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('取消')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('保存')),
        ],
      ),
    );
    if (confirmed != true) return;
    final nickName = controller.text.trim();
    if (nickName.isEmpty) {
      ToastUtils.showError('昵称不能为空');
      return;
    }
    try {
      await userApi.modifyNickName(nickName);
      await Get.find<UserController>().load(force: true);
      if (!mounted) return;
      ToastUtils.showSuccess('昵称已更新');
    } catch (e) {
      ToastUtils.showError(e.toString());
    }
  }

  Future<void> _doAuth() async {
    final nameController = TextEditingController();
    final idController = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surfaceHigh,
        title: const Text('实名认证', style: TextStyle(fontSize: 16)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              '实名认证后将自动为你创建链上地址',
              style: TextStyle(fontSize: 11.5, color: AppColors.textMuted),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: nameController,
              decoration: const InputDecoration(hintText: '真实姓名'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: idController,
              decoration: const InputDecoration(hintText: '身份证号'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('取消')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('提交认证')),
        ],
      ),
    );
    if (confirmed != true) return;
    if (nameController.text.trim().isEmpty || idController.text.trim().isEmpty) {
      ToastUtils.showError('请填写完整信息');
      return;
    }
    LoadingDialog.show('认证中...');
    try {
      await userApi.auth(nameController.text.trim(), idController.text.trim());
      await Get.find<UserController>().load(force: true);
      LoadingDialog.hide();
      if (!mounted) return;
      ToastUtils.showSuccess('实名认证成功');
    } catch (e) {
      LoadingDialog.hide();
      ToastUtils.showError(e.toString());
    }
  }

  Future<void> _changePassword() async {
    final oldController = TextEditingController();
    final newController = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surfaceHigh,
        title: const Text('修改密码', style: TextStyle(fontSize: 16)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: oldController,
              obscureText: true,
              decoration: const InputDecoration(hintText: '旧密码'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: newController,
              obscureText: true,
              decoration: const InputDecoration(hintText: '新密码（至少 6 位）'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('取消')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('确认修改')),
        ],
      ),
    );
    if (confirmed != true) return;
    if (newController.text.trim().length < 6) {
      ToastUtils.showError('新密码至少 6 位');
      return;
    }
    try {
      await userApi.modifyPassword(oldController.text.trim(), newController.text.trim());
      if (!mounted) return;
      ToastUtils.showSuccess('密码修改成功');
    } catch (e) {
      ToastUtils.showError(e.toString());
    }
  }

  Future<void> _logout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surfaceHigh,
        title: const Text('退出登录', style: TextStyle(fontSize: 16)),
        content: const Text('确定要退出当前账号吗？', style: TextStyle(fontSize: 12.5)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('取消')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('退出', style: TextStyle(color: AppColors.danger)),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await authApi.logout();
    await tokenManager.clear();
    Get.find<UserController>().clear();
    Get.offAll(() => const LoginPage());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: AppRefresh(
          onRefresh: () async {
            await Get.find<UserController>().load(force: true);
            await _loadStats();
          },
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(18, 6, 18, 30),
                child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Text(
                      '我的',
                      style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, letterSpacing: 0.4),
                    ),
                    const Spacer(),
                    IconButton(
                      onPressed: () => Get.to(() => const SettingsPage()),
                      icon: const Icon(Icons.settings_outlined, color: AppColors.textMuted),
                    ),
                  ],
                ),
                ValueListenableBuilder<bool>(
                  valueListenable: DemoMode.notifier,
                  builder: (context, demo, _) {
                    if (!demo) return const SizedBox.shrink();
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                        decoration: BoxDecoration(
                          color: AppColors.gold.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.gold.withValues(alpha: 0.25)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.cloud_off_outlined, size: 15, color: AppColors.gold),
                            const SizedBox(width: 8),
                            const Expanded(
                              child: Text(
                                '当前为演示数据，后端连接后可查看真实账户信息',
                                style: TextStyle(fontSize: 10.5, color: AppColors.gold),
                              ),
                            ),
                            GestureDetector(
                              onTap: _retry,
                              child: const Text(
                                '重试',
                                style: TextStyle(
                                  fontSize: 10.5,
                                  color: AppColors.accent,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
                Obx(() {
                  final controller = Get.find<UserController>();
                  final user = controller.user.value;
                  return GlassCard(
                    padding: const EdgeInsets.all(18),
                    gradient: const LinearGradient(
                      colors: [Color(0xFF2A1F52), Color(0xFF132A45)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 62,
                              height: 62,
                              decoration: BoxDecoration(
                                gradient: AppColors.brandGradient,
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.primary.withValues(alpha: 0.4),
                                    blurRadius: 18,
                                  ),
                                ],
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                user?.nickName.isNotEmpty == true ? user!.nickName[0] : 'C',
                                style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    user?.nickName ?? '未登录',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900),
                                  ),
                                  const SizedBox(height: 6),
                                  Row(
                                    children: [
                                      StateChip(
                                        label: user?.roleLabel ?? '收藏家',
                                        color: AppColors.gold,
                                        filled: true,
                                      ),
                                      const SizedBox(width: 8),
                                      StateChip(
                                        label: user?.certification == true ? '已实名' : '未实名',
                                        color: user?.certification == true ? AppColors.success : AppColors.textMuted,
                                        filled: true,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    Formatters.maskPhone(user?.telephone),
                                    style: const TextStyle(fontSize: 11.5, color: AppColors.textMuted),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.06),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.confirmation_number_outlined, size: 15, color: AppColors.accent),
                              const SizedBox(width: 8),
                              Text(
                                '邀请码 ${user?.inviteCode.isEmpty == true ? '--' : user!.inviteCode}',
                                style: const TextStyle(fontSize: 11.5, color: AppColors.text),
                              ),
                              const Spacer(),
                              GestureDetector(
                                onTap: () {
                                  if (user?.inviteCode.isEmpty == true) return;
                                  Clipboard.setData(ClipboardData(text: user!.inviteCode));
                                  ToastUtils.showSuccess('邀请码已复制');
                                },
                                child: const Text(
                                  '复制',
                                  style: TextStyle(fontSize: 11, color: AppColors.accent, fontWeight: FontWeight.w700),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                }),
                const SizedBox(height: 14),
                GlassCard(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Row(
                    children: [
                      _statItem('$_heldCount', '持有藏品', () => Get.to(() => const HeldCollectionsPage())),
                      _statDivider(),
                      _statItem('$_score', '邀请积分', () => Get.to(() => const InvitePage())),
                      _statDivider(),
                      _statItem(_rank == 0 ? '--' : 'No.$_rank', '邀请排名', () => Get.to(() => const InvitePage())),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                const SectionHeader(title: '我的服务'),
                GlassCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      _menuTile(Icons.auto_awesome_mosaic_outlined, '我的藏品', AppColors.accent,
                          () => Get.to(() => const HeldCollectionsPage())),
                      _line(),
                      _menuTile(Icons.card_giftcard_outlined, '邀请有礼', AppColors.primarySoft,
                          () => Get.to(() => const InvitePage())),
                      _line(),
                      _menuTile(Icons.verified_user_outlined, '实名认证', AppColors.success, _doAuth),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                const SectionHeader(title: '账户设置'),
                GlassCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      _menuTile(Icons.badge_outlined, '修改昵称', AppColors.textMuted, _editNickName),
                      _line(),
                      _menuTile(Icons.lock_outline_rounded, '修改密码', AppColors.textMuted, _changePassword),
                      _line(),
                      _menuTile(Icons.dns_outlined, '服务地址', AppColors.textMuted,
                          () => Get.to(() => const SettingsPage())),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: _logout,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.danger,
                      side: BorderSide(color: AppColors.danger.withValues(alpha: 0.4)),
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    child: const Text('退出登录', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600)),
                  ),
                ),
                const SizedBox(height: 18),
                const Center(
                  child: Text(
                    'Curion · 数字藏品客户端 v1.0.0',
                    style: TextStyle(fontSize: 10.5, color: AppColors.textMuted),
                  ),
                ),
              ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statItem(String value, String label, VoidCallback onTap) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Column(
          children: [
            Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
            const SizedBox(height: 4),
            Text(label, style: const TextStyle(fontSize: 10.5, color: AppColors.textMuted)),
          ],
        ),
      ),
    );
  }

  Widget _statDivider() => Container(width: 1, height: 26, color: Colors.white.withValues(alpha: 0.07));

  Widget _menuTile(IconData icon, String title, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(icon, size: 18, color: color),
            ),
            const SizedBox(width: 12),
            Expanded(child: Text(title, style: const TextStyle(fontSize: 13.5))),
            const Icon(Icons.chevron_right_rounded, size: 20, color: AppColors.textMuted),
          ],
        ),
      ),
    );
  }

  Widget _line() => Divider(height: 1, color: Colors.white.withValues(alpha: 0.05));
}
