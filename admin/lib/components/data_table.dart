import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// 管理端列表列定义：flex 用于自适应分配剩余宽度
class AdminTableColumn {
  final String label;
  final int flex;
  final Alignment alignment;

  const AdminTableColumn(this.label, this.flex, {this.alignment = Alignment.centerLeft});
}

class AdminTableHeader extends StatelessWidget {
  final List<AdminTableColumn> columns;

  const AdminTableHeader({super.key, required this.columns});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
      decoration: const BoxDecoration(
        color: AppColors.fieldBg,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          for (final column in columns)
            Expanded(
              flex: column.flex,
              child: Align(
                alignment: column.alignment,
                child: Text(
                  column.label,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textMuted,
                    letterSpacing: 0.2,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class AdminTableRow extends StatefulWidget {
  final List<int> flexes;
  final List<Widget> cells;
  final VoidCallback? onTap;

  const AdminTableRow({
    super.key,
    required this.flexes,
    required this.cells,
    this.onTap,
  });

  @override
  State<AdminTableRow> createState() => _AdminTableRowState();
}

class _AdminTableRowState extends State<AdminTableRow> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: widget.onTap == null ? MouseCursor.defer : SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: Material(
        color: _hover ? const Color(0xFFF9FAFE) : Colors.white,
        child: InkWell(
          onTap: widget.onTap,
          hoverColor: Colors.transparent,
          child: Container(
            constraints: const BoxConstraints(minHeight: 72),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(color: AppColors.border.withValues(alpha: 0.75)),
              ),
            ),
            child: Row(
              children: [
                for (var i = 0; i < widget.cells.length; i++)
                  Expanded(
                    flex: i < widget.flexes.length ? widget.flexes[i] : 1,
                    child: widget.cells[i],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class TableCountChip extends StatelessWidget {
  final int total;

  const TableCountChip({super.key, required this.total});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 42,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: AppColors.fieldBg,
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: AppColors.border),
      ),
      child: Center(
        widthFactor: 1,
        child: Text(
          '共 $total 条',
          style: const TextStyle(fontSize: 11.5, color: AppColors.textMuted),
        ),
      ),
    );
  }
}
