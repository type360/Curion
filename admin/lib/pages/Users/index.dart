import 'package:flutter/material.dart';

import '../../api/admin_api.dart';
import '../../components/data_table.dart';
import '../../components/ui.dart';
import '../../theme/app_theme.dart';
import '../../utils/Formatters.dart';
import '../../utils/ToastUtils.dart';
import '../../viewmodels/models.dart';

class UsersPage extends StatefulWidget {
  const UsersPage({super.key});

  @override
  State<UsersPage> createState() => _UsersPageState();
}

class _UsersPageState extends State<UsersPage> {
  final _searchController = TextEditingController();

  List<AdminUser> _items = [];
  int _total = 0;
  int _page = 1;
  final int _pageSize = 10;
  String _state = 'ACTIVE';
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _load({bool notify = false}) async {
    // 手动刷新时不替换整个列表，避免页面闪白
    if (mounted && !notify) setState(() => _loading = true);
    try {
      final result = await adminApi.userList(
        state: _state,
        keyword: _searchController.text.trim(),
        pageSize: _pageSize,
        currentPage: _page,
      );
      if (!mounted) return;
      setState(() {
        _items = result.list;
        // 后端用户分页的 total 未正确返回时，至少保证前端计数可用
        _total = result.total > 0 ? result.total : result.list.length;
      });
      if (notify) ToastUtils.showSuccess('用户列表已刷新');
    } catch (e) {
      if (mounted) ToastUtils.showError(e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _toggleFreeze(AdminUser user) async {
    final freeze = !user.frozen;
    final confirmed = await showConfirmDialog(
      context,
      title: freeze ? '冻结用户' : '解冻用户',
      content: freeze
          ? '确定要冻结「${user.nickName}」吗？冻结后该用户将无法购买藏品。'
          : '确定要解冻「${user.nickName}」吗？解冻后用户可恢复正常交易。',
      confirmText: freeze ? '确认冻结' : '确认解冻',
      danger: freeze,
    );
    if (!confirmed) return;
    LoadingDialog.show(freeze ? '冻结中...' : '解冻中...');
    try {
      if (freeze) {
        await adminApi.freezeUser(user.userId);
      } else {
        await adminApi.unfreezeUser(user.userId);
      }
      LoadingDialog.hide();
      if (!mounted) return;
      ToastUtils.showSuccess(freeze ? '用户已冻结' : '用户已解冻');
      _load();
    } catch (e) {
      LoadingDialog.hide();
      ToastUtils.showError(e.toString());
    }
  }

  void _showDetail(AdminUser user) {
    final actionColor = user.frozen ? AppColors.success : AppColors.danger;
    showDialog<void>(
      context: context,
      builder: (dialogContext) => Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: SizedBox(
          width: 540,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(22),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFFF6F4FF), Color(0xFFF0F9FF)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
                ),
                child: Row(
                  children: [
                    _avatar(user, size: 54),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user.nickName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 7),
                          Row(
                            children: [
                              _roleBadge(user),
                              const SizedBox(width: 8),
                              StatusBadge.user(user.state),
                            ],
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(dialogContext),
                      icon: const Icon(Icons.close_rounded, size: 19, color: AppColors.textMuted),
                    ),
                  ],
                ),
              ),
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 480),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(22, 18, 22, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 3,
                            height: 14,
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Text(
                            '账号信息',
                            style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(child: _detailItem(Icons.tag_rounded, '用户 ID', user.userId)),
                          const SizedBox(width: 14),
                          Expanded(child: _detailItem(Icons.phone_outlined, '手机号', user.telephone)),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _detailItem(
                              Icons.verified_user_outlined,
                              '实名状态',
                              user.certification ? '已实名' : '未实名',
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: _detailItem(
                              Icons.confirmation_number_outlined,
                              '邀请码',
                              user.inviteCode.isEmpty ? '--' : user.inviteCode,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _detailItem(
                              Icons.calendar_today_outlined,
                              '注册时间',
                              Formatters.dateTime(user.createTime),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(child: _detailItem(Icons.badge_outlined, '用户角色', user.roleLabel)),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _detailItem(
                        Icons.link_rounded,
                        '链上地址',
                        user.blockChainUrl.isEmpty ? '--' : user.blockChainUrl,
                        maxLines: 3,
                      ),
                    ],
                  ),
                ),
              ),
              const Divider(height: 1),
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 12, 22, 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    SecondaryButton(
                      text: '关闭',
                      onPressed: () => Navigator.pop(dialogContext),
                    ),
                    if (user.userRole != 'ADMIN') ...[
                      const SizedBox(width: 10),
                      SizedBox(
                        height: 42,
                        child: OutlinedButton.icon(
                          onPressed: () {
                            Navigator.pop(dialogContext);
                            _toggleFreeze(user);
                          },
                          icon: Icon(
                            user.frozen ? Icons.lock_open_rounded : Icons.block_rounded,
                            size: 16,
                            color: actionColor,
                          ),
                          label: Text(
                            user.frozen ? '解冻账号' : '冻结账号',
                            style: TextStyle(fontSize: 12.5, color: actionColor),
                          ),
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(color: actionColor.withValues(alpha: 0.5)),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _avatar(AdminUser user, {double size = 40}) {
    final isAdmin = user.userRole == 'ADMIN';
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        gradient: isAdmin ? AppColors.primaryGradient : null,
        color: isAdmin ? null : AppColors.primary.withValues(alpha: 0.1),
        shape: BoxShape.circle,
      ),
      child: Text(
        user.nickName.isEmpty ? '?' : user.nickName[0],
        style: TextStyle(
          fontSize: size * 0.38,
          color: isAdmin ? Colors.white : AppColors.primary,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _roleBadge(AdminUser user) {
    final isAdmin = user.userRole == 'ADMIN';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: isAdmin ? AppColors.primary.withValues(alpha: 0.08) : Colors.white,
        borderRadius: BorderRadius.circular(5),
        border: Border.all(
          color: isAdmin ? AppColors.primary.withValues(alpha: 0.2) : AppColors.border,
        ),
      ),
      child: Text(
        user.roleLabel,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: isAdmin ? AppColors.primary : AppColors.textMuted,
        ),
      ),
    );
  }

  Widget _detailItem(
    IconData icon,
    String label,
    String value, {
    int maxLines = 1,
  }) {
    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: AppColors.fieldBg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: AppColors.primary),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(fontSize: 10.5, color: AppColors.textLight),
                ),
                const SizedBox(height: 3),
                Text(
                  value,
                  maxLines: maxLines,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12, color: AppColors.text, height: 1.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 900;
        return Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const PageHeader(
                title: '用户管理',
                subtitle: '查看平台注册用户，管理账号状态与实名信息',
              ),
              const SizedBox(height: 16),
              AdminCard(
                padding: const EdgeInsets.all(14),
                child: Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    SearchField(
                      controller: _searchController,
                      hint: '搜索昵称 / 手机号',
                      onSearch: () {
                        _page = 1;
                        _load();
                      },
                    ),
                    AdminDropdown(
                      value: _state,
                      width: 140,
                      options: const [
                        ('ACTIVE', '正常'),
                        ('AUTH', '已实名'),
                        ('INIT', '待实名'),
                        ('FROZEN', '已冻结'),
                      ],
                      onChanged: (v) {
                        setState(() => _state = v);
                        _page = 1;
                        _load();
                      },
                    ),
                    SecondaryButton(text: '刷新', icon: Icons.refresh_rounded, onPressed: () => _load(notify: true)),
                    TableCountChip(total: _total),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Expanded(
                child: AdminCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      Expanded(
                        child: _loading
                            ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
                            : _items.isEmpty
                                ? const EmptyView(text: '暂无用户数据', icon: Icons.people_outline)
                                : wide
                                    ? _table()
                                    : _cardList(),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        decoration: const BoxDecoration(
                          border: Border(top: BorderSide(color: AppColors.border)),
                        ),
                        child: PaginationBar(
                          page: _page,
                          size: _pageSize,
                          total: _total,
                          onPageChanged: (value) {
                            setState(() => _page = value);
                            _load();
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _table() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Column(
        children: [
          const AdminTableHeader(
            columns: [
              AdminTableColumn('用户信息', 30),
              AdminTableColumn('手机号', 16),
              AdminTableColumn('角色', 12),
              AdminTableColumn('状态', 12),
              AdminTableColumn('注册时间', 18),
              AdminTableColumn('操作', 12, alignment: Alignment.centerRight),
            ],
          ),
          Expanded(
            child: ListView.builder(
              itemCount: _items.length,
              itemBuilder: (context, index) => _userRow(_items[index]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _userRow(AdminUser user) {
    return AdminTableRow(
      flexes: const [30, 16, 12, 12, 18, 12],
      onTap: () => _showDetail(user),
      cells: [
        Row(
          children: [
            _avatar(user, size: 40),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user.nickName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'ID ${user.userId} · ${user.certification ? '已实名' : '未实名'}',
                    style: const TextStyle(fontSize: 10, color: AppColors.textLight),
                  ),
                ],
              ),
            ),
          ],
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: Text(
            user.telephone,
            style: const TextStyle(fontSize: 12, color: AppColors.text),
          ),
        ),
        Align(alignment: Alignment.centerLeft, child: _roleBadge(user)),
        Align(alignment: Alignment.centerLeft, child: StatusBadge.user(user.state)),
        Align(
          alignment: Alignment.centerLeft,
          child: Text(
            Formatters.dateTime(user.createTime),
            style: const TextStyle(fontSize: 11.5, color: AppColors.textMuted),
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            IconButton(
              tooltip: '查看详情',
              onPressed: () => _showDetail(user),
              icon: const Icon(Icons.visibility_outlined, size: 18),
              color: AppColors.textMuted,
              padding: EdgeInsets.zero,
              visualDensity: VisualDensity.compact,
              constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
            ),
            if (user.userRole != 'ADMIN')
              IconButton(
                tooltip: user.frozen ? '解冻账号' : '冻结账号',
                onPressed: () => _toggleFreeze(user),
                icon: Icon(
                  user.frozen ? Icons.lock_open_rounded : Icons.block_rounded,
                  size: 18,
                ),
                color: user.frozen ? AppColors.success : AppColors.danger,
                padding: EdgeInsets.zero,
                visualDensity: VisualDensity.compact,
                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
              ),
          ],
        ),
      ],
    );
  }

  Widget _cardList() {
    return ListView.separated(
      padding: const EdgeInsets.all(14),
      itemCount: _items.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final user = _items[index];
        return Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => _showDetail(user),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  _avatar(user, size: 44),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                user.nickName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                              ),
                            ),
                            StatusBadge.user(user.state),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            _roleBadge(user),
                            const SizedBox(width: 6),
                            Text(
                              user.certification ? '已实名' : '未实名',
                              style: TextStyle(
                                fontSize: 10,
                                color: user.certification ? AppColors.success : AppColors.textLight,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${user.telephone} · 注册于 ${Formatters.date(user.createTime)}',
                          style: const TextStyle(fontSize: 10.5, color: AppColors.textMuted),
                        ),
                      ],
                    ),
                  ),
                  PopupMenuButton<String>(
                    icon: const Icon(Icons.more_horiz_rounded, size: 19, color: AppColors.textMuted),
                    onSelected: (value) {
                      if (value == 'detail') {
                        _showDetail(user);
                      } else {
                        _toggleFreeze(user);
                      }
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'detail',
                        child: Text('查看详情', style: TextStyle(fontSize: 12.5)),
                      ),
                      if (user.userRole != 'ADMIN')
                        PopupMenuItem(
                          value: 'freeze',
                          child: Text(
                            user.frozen ? '解冻账号' : '冻结账号',
                            style: TextStyle(
                              fontSize: 12.5,
                              color: user.frozen ? AppColors.success : AppColors.danger,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
