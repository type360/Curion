import 'package:flutter/material.dart';

import '../../api/admin_api.dart';
import '../../components/data_table.dart';
import '../../components/ui.dart';
import '../../theme/app_theme.dart';
import '../../utils/Formatters.dart';
import '../../utils/ToastUtils.dart';
import '../../viewmodels/models.dart';

class CollectionsPage extends StatefulWidget {
  const CollectionsPage({super.key});

  @override
  State<CollectionsPage> createState() => _CollectionsPageState();
}

class _CollectionsPageState extends State<CollectionsPage> {
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();

  List<CollectionItem> _items = [];
  int _total = 0;
  int _page = 1;
  int _pageSize = 10;
  String _state = 'SUCCEED';
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _load({bool notify = false}) async {
    // 手动刷新时不替换整个列表，避免页面闪白
    if (mounted && !notify) setState(() => _loading = true);
    try {
      final result = await adminApi.collectionList(
        state: _state,
        keyword: _searchController.text.trim(),
        pageSize: _pageSize,
        currentPage: _page,
      );
      if (!mounted) return;
      setState(() {
        _items = result.list;
        _total = result.total;
      });
      if (notify) ToastUtils.showSuccess('藏品列表已刷新');
    } catch (e) {
      if (mounted) ToastUtils.showError(e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _openCreate() async {
    final data = await showDialog<Map<String, dynamic>>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const _CollectionFormDialog(),
    );
    if (data == null) return;
    LoadingDialog.show('正在创建藏品...');
    try {
      await adminApi.createCollection(data);
      LoadingDialog.hide();
      if (!mounted) return;
      ToastUtils.showSuccess('藏品创建成功');
      _page = 1;
      _load();
    } catch (e) {
      LoadingDialog.hide();
      ToastUtils.showError(e.toString());
    }
  }

  Future<void> _editInventory(CollectionItem item) async {
    final controller = TextEditingController(text: '${item.inventory}');
    final value = await _showNumberDialog('修改库存', '当前库存 ${item.inventory}', controller, integer: true);
    if (value == null) return;
    try {
      await adminApi.modifyInventory(item.id, value.toInt());
      ToastUtils.showSuccess('库存已更新');
      _load();
    } catch (e) {
      ToastUtils.showError(e.toString());
    }
  }

  Future<void> _editPrice(CollectionItem item) async {
    final controller = TextEditingController(text: item.price.toStringAsFixed(2));
    final value = await _showNumberDialog('修改价格', '当前价格 ${Formatters.money(item.price)}', controller);
    if (value == null) return;
    try {
      await adminApi.modifyPrice(item.id, value);
      ToastUtils.showSuccess('价格已更新');
      _load();
    } catch (e) {
      ToastUtils.showError(e.toString());
    }
  }

  Future<double?> _showNumberDialog(
    String title,
    String subtitle,
    TextEditingController controller, {
    bool integer = false,
  }) async {
    return showDialog<double>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        title: Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(subtitle, style: const TextStyle(fontSize: 11.5, color: AppColors.textMuted)),
            const SizedBox(height: 14),
            TextField(
              controller: controller,
              keyboardType: TextInputType.numberWithOptions(decimal: !integer),
              decoration: InputDecoration(hintText: integer ? '请输入新的库存' : '请输入新的价格'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('取消')),
          TextButton(
            onPressed: () {
              final value = integer
                  ? double.tryParse(controller.text.trim())
                  : double.tryParse(controller.text.trim());
              if (value == null) {
                ToastUtils.showError('请输入有效数字');
                return;
              }
              Navigator.pop(context, value);
            },
            child: const Text('保存'),
          ),
        ],
      ),
    );
  }

  Future<void> _airDrop(CollectionItem item) async {
    final userIdController = TextEditingController();
    final quantityController = TextEditingController(text: '1');
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        title: const Text('藏品空投', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
        content: SizedBox(
          width: 360,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '向指定用户发放「${item.name}」，当前库存 ${item.inventory}',
                style: const TextStyle(fontSize: 11.5, color: AppColors.textMuted, height: 1.6),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: userIdController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(hintText: '接收用户 ID'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: quantityController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(hintText: '空投数量'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('取消')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('确认空投')),
        ],
      ),
    );
    if (confirmed != true) return;
    final userId = userIdController.text.trim();
    final quantity = int.tryParse(quantityController.text.trim()) ?? 0;
    if (userId.isEmpty || quantity <= 0) {
      ToastUtils.showError('请填写接收用户与数量');
      return;
    }
    LoadingDialog.show('空投中...');
    try {
      await adminApi.airDrop(
        collectionId: item.id,
        recipientUserId: userId,
        quantity: quantity,
      );
      LoadingDialog.hide();
      if (!mounted) return;
      ToastUtils.showSuccess('空投成功');
      _load();
    } catch (e) {
      LoadingDialog.hide();
      ToastUtils.showError(e.toString());
    }
  }

  Future<void> _showAirDropRecords(CollectionItem item) async {
    LoadingDialog.show('加载空投记录...');
    PageResult<AirDropRecord> result;
    try {
      result = await adminApi.airDropList(collectionId: item.id, pageSize: 20);
    } catch (e) {
      LoadingDialog.hide();
      ToastUtils.showError(e.toString());
      return;
    }
    LoadingDialog.hide();
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        title: Text('${item.name} · 空投记录', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
        content: SizedBox(
          width: 480,
          child: result.list.isEmpty
              ? const Padding(
                  padding: EdgeInsets.symmetric(vertical: 30),
                  child: EmptyView(text: '暂无空投记录', icon: Icons.auto_awesome_outlined),
                )
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: result.list.map((e) {
                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(11),
                      decoration: BoxDecoration(
                        color: AppColors.fieldBg,
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.person_outline, size: 16, color: AppColors.primary),
                          const SizedBox(width: 7),
                          Expanded(
                            child: Text(
                              '用户 ${e.recipientUserId}',
                              style: const TextStyle(fontSize: 12),
                            ),
                          ),
                          Text(
                            '× ${e.quantity}',
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(width: 14),
                          Text(
                            Formatters.dateTime(e.airDropTime),
                            style: const TextStyle(fontSize: 10.5, color: AppColors.textLight),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('关闭')),
        ],
      ),
    );
  }

  Future<void> _remove(CollectionItem item) async {
    final confirmed = await showConfirmDialog(
      context,
      title: '下架藏品',
      content: '确定要下架「${item.name}」吗？下架后用户将无法购买。',
      confirmText: '确认下架',
      danger: true,
    );
    if (!confirmed) return;
    LoadingDialog.show('正在下架...');
    try {
      await adminApi.removeCollection(item.id);
      LoadingDialog.hide();
      if (!mounted) return;
      ToastUtils.showSuccess('藏品已下架');
      _load();
    } catch (e) {
      LoadingDialog.hide();
      ToastUtils.showError(e.toString());
    }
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
              PageHeader(
                title: '藏品管理',
                subtitle: '管理平台数字藏品的发行、库存、价格与空投',
                actions: [
                  PrimaryButton(text: '新建藏品', icon: Icons.add_rounded, onPressed: _openCreate),
                ],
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
                      hint: '搜索藏品名称',
                      onSearch: () {
                        _page = 1;
                        _load();
                      },
                    ),
                    AdminDropdown(
                      value: _state,
                      width: 140,
                      options: const [
                        ('SUCCEED', '已上链'),
                        ('INIT', '待上链'),
                        ('REMOVED', '已下架'),
                      ],
                      onChanged: (v) {
                        setState(() => _state = v);
                        _page = 1;
                        _load();
                      },
                    ),
                    SecondaryButton(
                      text: '刷新',
                      icon: Icons.refresh_rounded,
                      onPressed: () => _load(notify: true),
                    ),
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
                                ? const EmptyView(text: '暂无藏品数据', icon: Icons.layers_outlined)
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
              AdminTableColumn('藏品信息', 32),
              AdminTableColumn('价格', 11),
              AdminTableColumn('发行 / 库存', 19),
              AdminTableColumn('发售时间', 18),
              AdminTableColumn('状态', 10),
              AdminTableColumn('操作', 10, alignment: Alignment.centerRight),
            ],
          ),
          Expanded(
            child: ListView.builder(
              itemCount: _items.length,
              itemBuilder: (context, index) => _collectionRow(_items[index]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _collectionRow(CollectionItem item) {
    final ratio = item.quantity <= 0 ? 0.0 : (item.inventory / item.quantity).clamp(0.0, 1.0);
    final stockColor = ratio <= 0.15
        ? AppColors.danger
        : (ratio <= 0.4 ? AppColors.gold : AppColors.success);
    return AdminTableRow(
      flexes: const [32, 11, 19, 18, 10, 10],
      cells: [
        Row(
          children: [
            CoverThumb(url: item.cover, size: 44, fallback: item.name),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'ID ${item.id}${item.canBook ? ' · 支持预约' : ' · 直接发售'}',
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
            Formatters.money(item.price),
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
          ),
        ),
        Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${item.inventory} / ${item.quantity}',
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(2),
              child: LinearProgressIndicator(
                value: ratio.toDouble(),
                minHeight: 4,
                backgroundColor: AppColors.border,
                valueColor: AlwaysStoppedAnimation(stockColor),
              ),
            ),
          ],
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: Text(
            Formatters.dateTime(item.saleTime),
            style: const TextStyle(fontSize: 11.5, color: AppColors.textMuted),
          ),
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: StatusBadge.goods(item.state),
        ),
        Align(
          alignment: Alignment.centerRight,
          child: _actionMenu(item),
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
        final item = _items[index];
        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.fieldBg,
            borderRadius: BorderRadius.circular(11),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              CoverThumb(url: item.cover, size: 52, fallback: item.name),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            item.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                          ),
                        ),
                        StatusBadge.goods(item.state),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Text(
                      '${Formatters.money(item.price)} · 库存 ${item.inventory}/${item.quantity}',
                      style: const TextStyle(fontSize: 10.5, color: AppColors.textMuted),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '发售 ${Formatters.dateTime(item.saleTime)}',
                      style: const TextStyle(fontSize: 10, color: AppColors.textLight),
                    ),
                  ],
                ),
              ),
              _actionMenu(item),
            ],
          ),
        );
      },
    );
  }

  Widget _actionMenu(CollectionItem item) {
    return PopupMenuButton<String>(
      tooltip: '更多操作',
      icon: const Icon(Icons.more_horiz_rounded, size: 19, color: AppColors.textMuted),
      onSelected: (value) {
        switch (value) {
          case 'inventory':
            _editInventory(item);
            break;
          case 'price':
            _editPrice(item);
            break;
          case 'airdrop':
            _airDrop(item);
            break;
          case 'records':
            _showAirDropRecords(item);
            break;
          case 'remove':
            _remove(item);
            break;
        }
      },
      itemBuilder: (context) => const [
        PopupMenuItem(value: 'inventory', child: Text('修改库存', style: TextStyle(fontSize: 12.5))),
        PopupMenuItem(value: 'price', child: Text('修改价格', style: TextStyle(fontSize: 12.5))),
        PopupMenuItem(value: 'airdrop', child: Text('空投藏品', style: TextStyle(fontSize: 12.5))),
        PopupMenuItem(value: 'records', child: Text('空投记录', style: TextStyle(fontSize: 12.5))),
        PopupMenuDivider(),
        PopupMenuItem(
          value: 'remove',
          child: Text('下架藏品', style: TextStyle(fontSize: 12.5, color: AppColors.danger)),
        ),
      ],
    );
  }
}

class _CollectionFormDialog extends StatefulWidget {
  const _CollectionFormDialog();

  @override
  State<_CollectionFormDialog> createState() => _CollectionFormDialogState();
}

class _CollectionFormDialogState extends State<_CollectionFormDialog> {
  final _nameController = TextEditingController();
  final _coverController = TextEditingController();
  final _detailController = TextEditingController();
  final _priceController = TextEditingController();
  final _quantityController = TextEditingController(text: '100');

  DateTime? _saleTime;
  bool _canBook = false;
  DateTime? _bookStartTime;
  DateTime? _bookEndTime;

  @override
  void dispose() {
    _nameController.dispose();
    _coverController.dispose();
    _detailController.dispose();
    _priceController.dispose();
    _quantityController.dispose();
    super.dispose();
  }

  Future<DateTime?> _pickDateTime(DateTime initial) async {
    final date = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2024),
      lastDate: DateTime(2100),
    );
    if (date == null || !mounted) return null;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initial),
    );
    if (time == null) return null;
    return DateTime(date.year, date.month, date.day, time.hour, time.minute);
  }

  void _submit() {
    final name = _nameController.text.trim();
    final cover = _coverController.text.trim();
    final price = double.tryParse(_priceController.text.trim());
    final quantity = int.tryParse(_quantityController.text.trim());
    if (name.isEmpty || cover.isEmpty) {
      ToastUtils.showError('请填写藏品名称与封面地址');
      return;
    }
    if (price == null || price <= 0) {
      ToastUtils.showError('请输入有效价格');
      return;
    }
    if (quantity == null || quantity < 1) {
      ToastUtils.showError('请输入有效数量');
      return;
    }
    if (_saleTime == null) {
      ToastUtils.showError('请选择发售时间');
      return;
    }
    if (_canBook && (_bookStartTime == null || _bookEndTime == null)) {
      ToastUtils.showError('请选择预约时间');
      return;
    }
    Navigator.pop(context, {
      'name': name,
      'cover': cover,
      'detail': _detailController.text.trim(),
      'price': price,
      'quantity': quantity,
      'saleTime': Formatters.apiDateTime(_saleTime!),
      'canBook': _canBook ? 1 : 0,
      if (_canBook) 'bookStartTime': Formatters.apiDateTime(_bookStartTime!),
      if (_canBook) 'bookEndTime': Formatters.apiDateTime(_bookEndTime!),
    });
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: SizedBox(
        width: 560,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 20, 14, 12),
              child: Row(
                children: [
                  const Expanded(
                    child: Text('新建藏品', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded, size: 19, color: AppColors.textMuted),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(22, 18, 22, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const _FormLabel('藏品名称 *'),
                    const SizedBox(height: 7),
                    TextField(
                      controller: _nameController,
                      decoration: const InputDecoration(hintText: '例如：Founders Pirate'),
                    ),
                    const SizedBox(height: 14),
                    const _FormLabel('封面图片地址 *'),
                    const SizedBox(height: 7),
                    TextField(
                      controller: _coverController,
                      decoration: const InputDecoration(hintText: 'https://...'),
                    ),
                    const SizedBox(height: 14),
                    const _FormLabel('藏品详情'),
                    const SizedBox(height: 7),
                    TextField(
                      controller: _detailController,
                      maxLines: 3,
                      decoration: const InputDecoration(hintText: '填写藏品介绍、创作背景等'),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const _FormLabel('价格（元）*'),
                              const SizedBox(height: 7),
                              TextField(
                                controller: _priceController,
                                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                decoration: const InputDecoration(hintText: '0.00'),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const _FormLabel('发行数量 *'),
                              const SizedBox(height: 7),
                              TextField(
                                controller: _quantityController,
                                keyboardType: TextInputType.number,
                                decoration: const InputDecoration(hintText: '100'),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    const _FormLabel('发售时间 *'),
                    const SizedBox(height: 7),
                    _dateTile(
                      _saleTime,
                      hint: '选择发售日期与时间',
                      onTap: () async {
                        final value = await _pickDateTime(_saleTime ?? DateTime.now().add(const Duration(days: 1)));
                        if (value != null) setState(() => _saleTime = value);
                      },
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _FormLabel('开启预约'),
                              SizedBox(height: 3),
                              Text(
                                '开售前允许用户预约提醒',
                                style: TextStyle(fontSize: 10.5, color: AppColors.textLight),
                              ),
                            ],
                          ),
                        ),
                        Switch(
                          value: _canBook,
                          onChanged: (v) => setState(() => _canBook = v),
                        ),
                      ],
                    ),
                    if (_canBook) ...[
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const _FormLabel('预约开始时间'),
                                const SizedBox(height: 7),
                                _dateTile(
                                  _bookStartTime,
                                  hint: '选择开始时间',
                                  onTap: () async {
                                    final value = await _pickDateTime(DateTime.now());
                                    if (value != null) setState(() => _bookStartTime = value);
                                  },
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const _FormLabel('预约结束时间'),
                                const SizedBox(height: 7),
                                _dateTile(
                                  _bookEndTime,
                                  hint: '选择结束时间',
                                  onTap: () async {
                                    final value = await _pickDateTime(DateTime.now().add(const Duration(days: 1)));
                                    if (value != null) setState(() => _bookEndTime = value);
                                  },
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 10),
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
                  SecondaryButton(text: '取消', onPressed: () => Navigator.pop(context)),
                  const SizedBox(width: 10),
                  PrimaryButton(text: '创建藏品', icon: Icons.check_rounded, onPressed: _submit),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _dateTile(DateTime? value, {required String hint, required VoidCallback onTap}) {
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: onTap,
      child: Container(
        height: 46,
        padding: const EdgeInsets.symmetric(horizontal: 13),
        decoration: BoxDecoration(
          color: AppColors.fieldBg,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            const Icon(Icons.calendar_today_outlined, size: 16, color: AppColors.textLight),
            const SizedBox(width: 8),
            Text(
              value == null ? hint : Formatters.dateTime(value),
              style: TextStyle(
                fontSize: 12.5,
                color: value == null ? AppColors.textLight : AppColors.text,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FormLabel extends StatelessWidget {
  final String text;

  const _FormLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.text),
    );
  }
}
