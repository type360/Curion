import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../utils/LocalImages.dart';

class AdminCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final double radius;

  const AdminCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.onTap,
    this.radius = 16,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(radius),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(radius),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(color: AppColors.border),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF0F172A).withValues(alpha: 0.04),
                blurRadius: 18,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: child,
        ),
      ),
    );
  }
}

class PageHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final List<Widget> actions;

  const PageHeader({
    super.key,
    required this.title,
    required this.subtitle,
    this.actions = const [],
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: AppColors.text),
              ),
              const SizedBox(height: 5),
              Text(subtitle, style: const TextStyle(fontSize: 12.5, color: AppColors.textMuted)),
            ],
          ),
        ),
        if (actions.isNotEmpty) Wrap(spacing: 10, children: actions),
      ],
    );
  }
}

class PrimaryButton extends StatelessWidget {
  final String text;
  final IconData? icon;
  final VoidCallback? onPressed;
  final bool loading;
  final double height;

  const PrimaryButton({
    super.key,
    required this.text,
    this.icon,
    this.onPressed,
    this.loading = false,
    this.height = 42,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !loading;
    return SizedBox(
      height: height,
      child: ElevatedButton.icon(
        onPressed: enabled ? onPressed : null,
        icon: loading
            ? const SizedBox(
                width: 15,
                height: 15,
                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
              )
            : (icon == null ? const SizedBox.shrink() : Icon(icon, size: 17)),
        label: Text(text, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          disabledBackgroundColor: AppColors.primary.withValues(alpha: 0.5),
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
        ),
      ),
    );
  }
}

class SecondaryButton extends StatelessWidget {
  final String text;
  final IconData? icon;
  final VoidCallback? onPressed;
  final Color? color;
  final double height;

  const SecondaryButton({
    super.key,
    required this.text,
    this.icon,
    this.onPressed,
    this.color,
    this.height = 42,
  });

  @override
  Widget build(BuildContext context) {
    final c = color ?? AppColors.textMuted;
    return SizedBox(
      height: height,
      child: OutlinedButton.icon(
        onPressed: onPressed,
        icon: icon == null ? const SizedBox.shrink() : Icon(icon, size: 16, color: c),
        label: Text(text, style: TextStyle(fontSize: 12.5, color: c, fontWeight: FontWeight.w500)),
        style: OutlinedButton.styleFrom(
          side: BorderSide(color: color ?? AppColors.border),
          padding: const EdgeInsets.symmetric(horizontal: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
        ),
      ),
    );
  }
}

class StatusBadge extends StatelessWidget {
  final String label;
  final Color color;

  const StatusBadge({super.key, required this.label, required this.color});

  factory StatusBadge.goods(String state) {
    Color color;
    switch (state) {
      case 'SELLING':
        color = AppColors.success;
        break;
      case 'COMING_SOON':
      case 'WAIT_FOR_SALE':
        color = AppColors.gold;
        break;
      case 'SOLD_OUT':
        color = AppColors.danger;
        break;
      default:
        color = AppColors.textLight;
    }
    String label;
    switch (state) {
      case 'SELLING':
        label = '发售中';
        break;
      case 'COMING_SOON':
        label = '即将开售';
        break;
      case 'WAIT_FOR_SALE':
        label = '等待开售';
        break;
      case 'SOLD_OUT':
        label = '已售罄';
        break;
      default:
        label = '未开售';
    }
    return StatusBadge(label: label, color: color);
  }

  factory StatusBadge.user(String state) {
    Color color;
    switch (state) {
      case 'ACTIVE':
        color = AppColors.success;
        break;
      case 'FROZEN':
        color = AppColors.danger;
        break;
      case 'AUTH':
        color = AppColors.accent;
        break;
      default:
        color = AppColors.gold;
    }
    String label;
    switch (state) {
      case 'ACTIVE':
        label = '正常';
        break;
      case 'FROZEN':
        label = '已冻结';
        break;
      case 'AUTH':
        label = '已实名';
        break;
      case 'INIT':
        label = '待实名';
        break;
      default:
        label = state;
    }
    return StatusBadge(label: label, color: color);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        label,
        style: TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.w600),
      ),
    );
  }
}

class CoverThumb extends StatelessWidget {
  final String url;
  final double size;
  final double radius;
  final String fallback;

  const CoverThumb({
    super.key,
    required this.url,
    this.size = 44,
    this.radius = 10,
    this.fallback = 'C',
  });

  @override
  Widget build(BuildContext context) {
    final border = BorderRadius.circular(radius);
    if (url.startsWith('assets/')) return _asset(url, border);
    final local = localPicForUrl(url);
    if (local != null) return _asset(local, border);
    if (url.isEmpty) return _fallback(border);
    return ClipRRect(
      borderRadius: border,
      child: Image.network(
        url,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _fallback(border),
      ),
    );
  }

  Widget _asset(String path, BorderRadius border) {
    return ClipRRect(
      borderRadius: border,
      child: Image.asset(
        path,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _fallback(border),
      ),
    );
  }

  Widget _fallback(BorderRadius border) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: border,
      ),
      alignment: Alignment.center,
      child: Text(
        fallback.isEmpty ? 'N' : fallback[0],
        style: TextStyle(color: Colors.white, fontSize: size * 0.36, fontWeight: FontWeight.w700),
      ),
    );
  }
}

class KpiCard extends StatelessWidget {
  final String label;
  final String value;
  final String hint;
  final IconData icon;
  final Color color;

  const KpiCard({
    super.key,
    required this.label,
    required this.value,
    required this.hint,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return AdminCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.success.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  hint,
                  style: const TextStyle(fontSize: 10, color: AppColors.success, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            value,
            style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: AppColors.text),
          ),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
        ],
      ),
    );
  }
}

class SearchField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final VoidCallback onSearch;
  final double width;

  const SearchField({
    super.key,
    required this.controller,
    required this.onSearch,
    this.hint = '搜索',
    this.width = 260,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: 42,
      child: TextField(
        controller: controller,
        onSubmitted: (_) => onSearch(),
        style: const TextStyle(fontSize: 13),
        decoration: InputDecoration(
          hintText: hint,
          prefixIcon: const Icon(Icons.search_rounded, size: 18, color: AppColors.textLight),
          suffixIcon: IconButton(
            onPressed: onSearch,
            icon: const Icon(Icons.arrow_forward_rounded, size: 16, color: AppColors.primary),
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
        ),
      ),
    );
  }
}

class AdminDropdown extends StatelessWidget {
  final String value;
  final List<(String, String)> options;
  final ValueChanged<String> onChanged;
  final double width;

  const AdminDropdown({
    super.key,
    required this.value,
    required this.options,
    required this.onChanged,
    this.width = 150,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: 42,
      child: DropdownButtonFormField<String>(
        initialValue: value,
        isExpanded: true,
        decoration: const InputDecoration(contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 0)),
        style: const TextStyle(fontSize: 13, color: AppColors.text),
        items: options
            .map((e) => DropdownMenuItem(value: e.$1, child: Text(e.$2, style: const TextStyle(fontSize: 13))))
            .toList(),
        onChanged: (v) {
          if (v != null) onChanged(v);
        },
      ),
    );
  }
}

class EmptyView extends StatelessWidget {
  final String text;
  final IconData icon;

  const EmptyView({super.key, this.text = '暂无数据', this.icon = Icons.inbox_outlined});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 50),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 42, color: AppColors.textLight),
            const SizedBox(height: 12),
            Text(text, style: const TextStyle(fontSize: 12.5, color: AppColors.textMuted)),
          ],
        ),
      ),
    );
  }
}

class PaginationBar extends StatelessWidget {
  final int page;
  final int size;
  final int total;
  final ValueChanged<int> onPageChanged;

  const PaginationBar({
    super.key,
    required this.page,
    required this.size,
    required this.total,
    required this.onPageChanged,
  });

  @override
  Widget build(BuildContext context) {
    final totalPages = size <= 0 ? 1 : ((total + size - 1) ~/ size).clamp(1, 9999);
    final current = page <= 0 ? 1 : page;
    return Row(
      children: [
        Text(
          '共 $total 条 · 第 $current / $totalPages 页',
          style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
        ),
        const Spacer(),
        IconButton(
          onPressed: current > 1 ? () => onPageChanged(current - 1) : null,
          icon: const Icon(Icons.chevron_left_rounded, size: 20),
          visualDensity: VisualDensity.compact,
        ),
        Container(
          width: 32,
          height: 30,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            '$current',
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.primary),
          ),
        ),
        IconButton(
          onPressed: current < totalPages ? () => onPageChanged(current + 1) : null,
          icon: const Icon(Icons.chevron_right_rounded, size: 20),
          visualDensity: VisualDensity.compact,
        ),
      ],
    );
  }
}

class DemoBanner extends StatelessWidget {
  final VoidCallback onRetry;

  const DemoBanner({super.key, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.gold.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.cloud_off_outlined, size: 16, color: AppColors.gold),
          const SizedBox(width: 8),
          const Expanded(
            child: Text(
              '后端管理服务未连接，当前为演示数据。部署 curion-admin 后可在系统设置中修改服务地址。',
              style: TextStyle(fontSize: 11.5, color: Color(0xFF92400E)),
            ),
          ),
          TextButton(
            onPressed: onRetry,
            child: const Text('重试连接', style: TextStyle(fontSize: 11.5, color: AppColors.primary)),
          ),
        ],
      ),
    );
  }
}

Future<bool> showConfirmDialog(
  BuildContext context, {
  required String title,
  required String content,
  String confirmText = '确认',
  bool danger = false,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      title: Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
      content: Text(content, style: const TextStyle(fontSize: 13, color: AppColors.textMuted, height: 1.6)),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('取消')),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text(confirmText, style: TextStyle(color: danger ? AppColors.danger : AppColors.primary)),
        ),
      ],
    ),
  );
  return result ?? false;
}
