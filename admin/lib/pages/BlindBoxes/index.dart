import 'package:flutter/material.dart';

import '../../api/admin_api.dart';
import '../../components/data_table.dart';
import '../../components/ui.dart';
import '../../theme/app_theme.dart';
import '../../utils/Formatters.dart';
import '../../utils/ToastUtils.dart';
import '../../viewmodels/models.dart';

class BlindBoxesPage extends StatefulWidget {
  const BlindBoxesPage({super.key});

  @override
  State<BlindBoxesPage> createState() => _BlindBoxesPageState();
}

class _BlindBoxesPageState extends State<BlindBoxesPage> {
  final _searchController = TextEditingController();

  List<BlindBoxItem> _items = [];
  int _total = 0;
  int _page = 1;
  final int _pageSize = 10;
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
    super.dispose();
  }

  Future<void> _load({bool notify = false}) async {
    // 手动刷新时不替换整个列表，避免页面闪白
    if (mounted && !notify) setState(() => _loading = true);
    try {
      final result = await adminApi.blindBoxList(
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
      if (notify) ToastUtils.showSuccess('盲盒列表已刷新');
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
      builder: (_) => const _BlindBoxFormDialog(),
    );
    if (data == null) return;
    LoadingDialog.show('正在创建盲盒...');
    try {
      await adminApi.createBlindBox(data);
      LoadingDialog.hide();
      if (!mounted) return;
      ToastUtils.showSuccess('盲盒创建成功');
      _page = 1;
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
                title: '盲盒管理',
                subtitle: '创建盲盒、配置内含藏品与稀有度分布',
                actions: [
                  PrimaryButton(text: '新建盲盒', icon: Icons.add_rounded, onPressed: _openCreate),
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
                      hint: '搜索盲盒名称',
                      onSearch: () {
                        _page = 1;
                        _load();
                      },
                    ),
                    AdminDropdown(
                      value: _state,
                      width: 140,
                      options: const [
                        ('SUCCEED', '已发布'),
                        ('INIT', '待处理'),
                        ('REMOVED', '已下架'),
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
                                ? const EmptyView(text: '暂无盲盒数据', icon: Icons.card_giftcard_outlined)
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
              AdminTableColumn('盲盒信息', 30),
              AdminTableColumn('价格', 11),
              AdminTableColumn('发行 / 库存', 19),
              AdminTableColumn('预约信息', 20),
              AdminTableColumn('状态', 10),
              AdminTableColumn('操作', 10, alignment: Alignment.centerRight),
            ],
          ),
          Expanded(
            child: ListView.builder(
              itemCount: _items.length,
              itemBuilder: (context, index) => _blindBoxRow(_items[index]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _blindBoxRow(BlindBoxItem item) {
    final ratio = item.quantity <= 0 ? 0.0 : (item.inventory / item.quantity).clamp(0.0, 1.0);
    final stockColor = ratio <= 0.15
        ? AppColors.danger
        : (ratio <= 0.4 ? AppColors.gold : AppColors.success);
    final bookingText = item.canBook && item.bookStartTime != null
        ? '${Formatters.date(item.bookStartTime)} 起'
        : '无需预约';
    return AdminTableRow(
      flexes: const [30, 11, 19, 20, 10, 10],
      onTap: () => _showBoxDetail(item),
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
                    'ID ${item.id} · 随机盲盒',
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
            bookingText,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 11.5, color: AppColors.textMuted, height: 1.5),
          ),
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: StatusBadge.goods(item.state),
        ),
        Align(
          alignment: Alignment.centerRight,
          child: IconButton(
            tooltip: '查看详情',
            onPressed: () => _showBoxDetail(item),
            icon: const Icon(Icons.visibility_outlined, size: 18, color: AppColors.textMuted),
          ),
        ),
      ],
    );
  }

  void _showBoxDetail(BlindBoxItem item) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        title: Row(
          children: [
            const Text('盲盒详情', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            const Spacer(),
            StatusBadge.goods(item.state),
          ],
        ),
        content: SizedBox(
          width: 440,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CoverThumb(url: item.cover, size: 96, radius: 12, fallback: item.name),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.name,
                            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            Formatters.money(item.price),
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: AppColors.primary,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '库存 ${item.inventory} / ${item.quantity}',
                            style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const Divider(height: 28),
                _detailRow('盲盒 ID', item.id),
                _detailRow('发行数量', '${item.quantity}'),
                _detailRow('剩余库存', '${item.inventory}'),
                _detailRow('预约信息', item.canBook ? '开启预约' : '无需预约'),
                _detailRow(
                  '发售时间',
                  item.saleTime == null ? '--' : Formatters.dateTime(item.saleTime),
                ),
                const SizedBox(height: 14),
                const Text('盲盒说明', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700)),
                const SizedBox(height: 6),
                Text(
                  item.detail.isEmpty ? '暂无盲盒说明' : item.detail,
                  style: const TextStyle(fontSize: 11.5, height: 1.7, color: AppColors.textMuted),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('关闭')),
        ],
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 76,
            child: Text(label, style: const TextStyle(fontSize: 11.5, color: AppColors.textMuted)),
          ),
          Expanded(
            child: Text(value, style: const TextStyle(fontSize: 11.5, color: AppColors.text)),
          ),
        ],
      ),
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
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _BlindBoxFormDialog extends StatefulWidget {
  const _BlindBoxFormDialog();

  @override
  State<_BlindBoxFormDialog> createState() => _BlindBoxFormDialogState();
}

class _BlindBoxFormDialogState extends State<_BlindBoxFormDialog> {
  final _nameController = TextEditingController();
  final _coverController = TextEditingController();
  final _detailController = TextEditingController();
  final _priceController = TextEditingController();
  final _quantityController = TextEditingController(text: '100');
  DateTime? _saleTime;

  final List<_BoxItemDraft> _items = [];

  @override
  void initState() {
    super.initState();
    _items.add(_BoxItemDraft());
  }

  @override
  void dispose() {
    _nameController.dispose();
    _coverController.dispose();
    _detailController.dispose();
    _priceController.dispose();
    _quantityController.dispose();
    for (final item in _items) {
      item.dispose();
    }
    super.dispose();
  }

  Future<DateTime?> _pickDateTime() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _saleTime ?? DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime(2024),
      lastDate: DateTime(2100),
    );
    if (date == null || !mounted) return null;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_saleTime ?? DateTime.now()),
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
      ToastUtils.showError('请填写盲盒名称与封面');
      return;
    }
    if (price == null || price <= 0) {
      ToastUtils.showError('请输入有效价格');
      return;
    }
    if (quantity == null || quantity < 1 || quantity > 1000) {
      ToastUtils.showError('数量需在 1-1000 之间');
      return;
    }
    if (_saleTime == null) {
      ToastUtils.showError('请选择发售时间');
      return;
    }
    final params = <Map<String, dynamic>>[];
    var sum = 0;
    for (final item in _items) {
      final itemName = item.nameController.text.trim();
      final itemQuantity = int.tryParse(item.quantityController.text.trim()) ?? 0;
      if (itemName.isEmpty) {
        ToastUtils.showError('请填写盲盒内藏品名称');
        return;
      }
      if (itemQuantity <= 0) {
        ToastUtils.showError('藏品数量必须大于 0');
        return;
      }
      sum += itemQuantity;
      params.add({
        'collectionName': itemName,
        'collectionCover': item.coverController.text.trim(),
        'collectionDetail': item.detailController.text.trim(),
        'quantity': itemQuantity,
        'referencePrice': double.tryParse(item.refPriceController.text.trim()) ?? 0,
        'rarity': item.rarity,
      });
    }
    if (sum != quantity) {
      ToastUtils.showError('内藏品数量之和（$sum）必须等于盲盒数量（$quantity）');
      return;
    }
    Navigator.pop(context, {
      'name': name,
      'cover': cover,
      'detail': _detailController.text.trim(),
      'price': price,
      'quantity': quantity,
      'saleTime': Formatters.apiDateTime(_saleTime!),
      'canBook': false,
      'collectionBoxParams': params,
    });
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: SizedBox(
        width: 760,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 20, 14, 12),
              child: Row(
                children: [
                  const Expanded(
                    child: Text('新建盲盒', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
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
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const _FormLabel('盲盒名称 *'),
                              const SizedBox(height: 7),
                              TextField(
                                controller: _nameController,
                                decoration: const InputDecoration(hintText: '例如：漫威超级英雄盲盒'),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const _FormLabel('封面图片地址 *'),
                              const SizedBox(height: 7),
                              TextField(
                                controller: _coverController,
                                decoration: const InputDecoration(hintText: 'https://...'),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    const _FormLabel('盲盒详情'),
                    const SizedBox(height: 7),
                    TextField(
                      controller: _detailController,
                      maxLines: 2,
                      decoration: const InputDecoration(hintText: '盲盒玩法与说明'),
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
                              const _FormLabel('盲盒数量 *'),
                              const SizedBox(height: 7),
                              TextField(
                                controller: _quantityController,
                                keyboardType: TextInputType.number,
                                decoration: const InputDecoration(hintText: '100'),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const _FormLabel('发售时间 *'),
                              const SizedBox(height: 7),
                              InkWell(
                                borderRadius: BorderRadius.circular(10),
                                onTap: () async {
                                  final value = await _pickDateTime();
                                  if (value != null) setState(() => _saleTime = value);
                                },
                                child: Container(
                                  height: 46,
                                  padding: const EdgeInsets.symmetric(horizontal: 12),
                                  decoration: BoxDecoration(
                                    color: AppColors.fieldBg,
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(color: AppColors.border),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(Icons.calendar_today_outlined, size: 15, color: AppColors.textLight),
                                      const SizedBox(width: 7),
                                      Expanded(
                                        child: Text(
                                          _saleTime == null ? '选择时间' : Formatters.dateTime(_saleTime),
                                          style: TextStyle(
                                            fontSize: 11.5,
                                            color: _saleTime == null ? AppColors.textLight : AppColors.text,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        const Text('内含藏品配置', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                        const SizedBox(width: 8),
                        const Expanded(
                          child: Text(
                            '所有藏品数量之和必须等于盲盒数量',
                            style: TextStyle(fontSize: 10.5, color: AppColors.textLight),
                          ),
                        ),
                        TextButton.icon(
                          onPressed: () => setState(() => _items.add(_BoxItemDraft())),
                          icon: const Icon(Icons.add_rounded, size: 15),
                          label: const Text('添加藏品', style: TextStyle(fontSize: 11.5)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    ...List.generate(_items.length, (index) {
                      final item = _items[index];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.fieldBg,
                          borderRadius: BorderRadius.circular(11),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Text(
                                  '藏品 ${index + 1}',
                                  style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600),
                                ),
                                const Spacer(),
                                if (_items.length > 1)
                                  InkWell(
                                    onTap: () {
                                      setState(() {
                                        final removed = _items.removeAt(index);
                                        removed.dispose();
                                      });
                                    },
                                    child: const Icon(Icons.delete_outline, size: 17, color: AppColors.danger),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Expanded(
                                  flex: 3,
                                  child: TextField(
                                    controller: item.nameController,
                                    decoration: const InputDecoration(hintText: '藏品名称', isDense: true),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  flex: 3,
                                  child: TextField(
                                    controller: item.coverController,
                                    decoration: const InputDecoration(hintText: '封面地址', isDense: true),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  flex: 2,
                                  child: TextField(
                                    controller: item.quantityController,
                                    keyboardType: TextInputType.number,
                                    decoration: const InputDecoration(hintText: '数量', isDense: true),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Expanded(
                                  flex: 3,
                                  child: TextField(
                                    controller: item.detailController,
                                    decoration: const InputDecoration(hintText: '藏品描述（选填）', isDense: true),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  flex: 3,
                                  child: TextField(
                                    controller: item.refPriceController,
                                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                    decoration: const InputDecoration(hintText: '参考价', isDense: true),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  flex: 2,
                                  child: DropdownButtonFormField<String>(
                                    initialValue: item.rarity,
                                    isExpanded: true,
                                    decoration: const InputDecoration(isDense: true),
                                    style: const TextStyle(fontSize: 12, color: AppColors.text),
                                    items: _rarities
                                        .map((e) => DropdownMenuItem(
                                              value: e.$1,
                                              child: Text(e.$2, style: const TextStyle(fontSize: 12)),
                                            ))
                                        .toList(),
                                    onChanged: (v) {
                                      if (v != null) setState(() => item.rarity = v);
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    }),
                    const SizedBox(height: 6),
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
                  PrimaryButton(text: '创建盲盒', icon: Icons.check_rounded, onPressed: _submit),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

const _rarities = [
  ('COMMON', '普通'),
  ('RARE', '稀有'),
  ('EPIC', '史诗'),
  ('LEGENDARY', '传说'),
  ('UNIQUE', '独特'),
  ('MYTHICAL', '神话'),
];

class _BoxItemDraft {
  final nameController = TextEditingController();
  final coverController = TextEditingController();
  final detailController = TextEditingController();
  final quantityController = TextEditingController(text: '10');
  final refPriceController = TextEditingController();
  String rarity = 'COMMON';

  void dispose() {
    nameController.dispose();
    coverController.dispose();
    detailController.dispose();
    quantityController.dispose();
    refPriceController.dispose();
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
