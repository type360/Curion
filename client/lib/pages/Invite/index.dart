import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../api/user_api.dart';
import '../../components/app_refresh.dart';
import '../../components/cards.dart';
import '../../components/ui.dart';
import '../../stores/UserController.dart';
import '../../theme/app_theme.dart';
import '../../utils/ToastUtils.dart';
import '../../viewmodels/models.dart';

class InvitePage extends StatefulWidget {
  const InvitePage({super.key});

  @override
  State<InvitePage> createState() => _InvitePageState();
}

class _InvitePageState extends State<InvitePage> {
  bool _loading = true;
  int _score = 0;
  int _rank = 0;
  String _inviteCode = '--';
  List<InviteRankItem> _ranks = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (mounted) setState(() => _loading = true);
    try {
      final score = await userApi.myScore();
      final rank = await userApi.myRank();
      final ranks = await userApi.topN(topN: 20);
      final my = Get.find<UserController>().user.value;
      if (!mounted) return;
      setState(() {
        _score = score;
        _rank = rank;
        _ranks = ranks;
        _inviteCode = (my?.inviteCode.isEmpty ?? true) ? '--' : my!.inviteCode;
      });
    } catch (e) {
      if (mounted) ToastUtils.showError(e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: AppRefresh(
          onRefresh: _load,
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 30),
              sliver: SliverList.list(
                children: [
              Row(
                children: [
                  IconButton(
                    onPressed: () => Get.back(),
                    icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
                  ),
                  const Text('邀请有礼', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
                  const Spacer(),
                  IconButton(
                    onPressed: _load,
                    icon: const Icon(Icons.refresh_rounded, color: AppColors.textMuted),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              GlassCard(
                padding: const EdgeInsets.all(20),
                gradient: const LinearGradient(
                  colors: [Color(0xFF3A2569), Color(0xFF0F3A52)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '邀请好友 · 一起收藏',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      '好友通过你的邀请码注册，双方均可获得积分奖励',
                      style: TextStyle(fontSize: 11.5, color: Colors.white70),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('我的积分', style: TextStyle(fontSize: 11, color: Colors.white60)),
                              const SizedBox(height: 4),
                              Text(
                                '$_score',
                                style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900),
                              ),
                            ],
                          ),
                        ),
                        Container(width: 1, height: 34, color: Colors.white24),
                        const SizedBox(width: 18),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('当前排名', style: TextStyle(fontSize: 11, color: Colors.white60)),
                              const SizedBox(height: 4),
                              Text(
                                _rank == 0 ? '--' : 'No.$_rank',
                                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.confirmation_number_outlined, size: 16, color: AppColors.accent),
                          const SizedBox(width: 8),
                          Text(
                            '邀请码  $_inviteCode',
                            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, letterSpacing: 0.5),
                          ),
                          const Spacer(),
                          GestureDetector(
                            onTap: () {
                              if (_inviteCode == '--') return;
                              Clipboard.setData(ClipboardData(text: _inviteCode));
                              ToastUtils.showSuccess('邀请码已复制');
                            },
                            child: const Text(
                              '复制',
                              style: TextStyle(fontSize: 11.5, color: AppColors.accent, fontWeight: FontWeight.w700),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              GlassCard(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text('活动规则', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
                    SizedBox(height: 10),
                    Text(
                      '1. 好友使用你的邀请码完成注册，即可成为你的有效邀请。\n'
                      '2. 每成功邀请 1 位好友，可获得 100 邀请积分。\n'
                      '3. 100 积分可在下单时抵扣 1 元。\n'
                      '4. 邀请积分排行榜每周更新，最终解释权归平台所有。',
                      style: TextStyle(fontSize: 11.5, height: 1.9, color: AppColors.textMuted),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              const SectionHeader(title: '邀请排行榜', subtitle: 'TOP 20'),
              if (_loading)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 40),
                  child: Center(child: CircularProgressIndicator(color: AppColors.accent)),
                )
              else if (_ranks.isEmpty)
                const EmptyState(text: '暂无排行数据', icon: Icons.emoji_events_outlined)
              else
                ...List.generate(_ranks.length, (index) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: InviteRankTile(index: index, item: _ranks[index]),
                  );
                }),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
