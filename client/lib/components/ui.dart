import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../utils/LocalImages.dart';

class CoverImage extends StatelessWidget {
  final String url;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? radius;
  final String fallbackText;

  const CoverImage({
    super.key,
    required this.url,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.radius,
    this.fallbackText = '藏品',
  });

  @override
  Widget build(BuildContext context) {
    final border = radius ?? BorderRadius.circular(16);
    if (url.startsWith('assets/')) return _asset(url, border);
    final local = localPicForUrl(url);
    if (local != null) return _asset(local, border);
    if (url.isEmpty) return _fallback(border);
    return ClipRRect(
      borderRadius: border,
      child: Image.network(
        url,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (_, __, ___) => _fallback(border),
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;
          return Container(
            width: width,
            height: height,
            decoration: BoxDecoration(gradient: AppColors.brandGradient, borderRadius: border),
            child: const Center(
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white54),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _asset(String path, BorderRadius border) {
    return ClipRRect(
      borderRadius: border,
      child: Image.asset(
        path,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (_, __, ___) => _fallback(border),
      ),
    );
  }

  Widget _fallback(BorderRadius border) {
    final letter = fallbackText.trim().isEmpty ? 'N' : fallbackText.trim()[0].toUpperCase();
    return Container(
      width: width,
      height: height,
      clipBehavior: Clip.hardEdge,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF2A2150), Color(0xFF123047)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: border,
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            top: -46,
            right: -34,
            child: _glow(AppColors.accent, 130),
          ),
          Positioned(
            bottom: -52,
            left: -36,
            child: _glow(AppColors.primary, 150),
          ),
          Text(
            letter,
            style: TextStyle(
              fontSize: (height ?? 80) * 0.3,
              fontWeight: FontWeight.w900,
              color: Colors.white.withValues(alpha: 0.62),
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
        gradient: RadialGradient(
          colors: [color.withValues(alpha: 0.45), color.withValues(alpha: 0)],
        ),
      ),
    );
  }
}

class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Gradient? gradient;
  final Color? color;
  final BorderRadius? radius;

  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
    this.gradient,
    this.color,
    this.radius,
  });

  @override
  Widget build(BuildContext context) {
    final r = radius ?? BorderRadius.circular(20);
    final content = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? AppColors.surface.withValues(alpha: 0.92),
        gradient: gradient,
        borderRadius: r,
        border: Border.all(color: Colors.white.withValues(alpha: 0.07)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: child,
    );
    if (onTap == null) return content;
    return InkWell(borderRadius: r, onTap: onTap, child: content);
  }
}

class GradientButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool loading;
  final IconData? icon;
  final LinearGradient? gradient;
  final double height;

  const GradientButton({
    super.key,
    required this.text,
    this.onPressed,
    this.loading = false,
    this.icon,
    this.gradient,
    this.height = 50,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !loading;
    return Opacity(
      opacity: enabled ? 1 : 0.5,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: enabled ? onPressed : null,
        child: Container(
          height: height,
          decoration: BoxDecoration(
            gradient: gradient ?? AppColors.brandGradient,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.35),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          alignment: Alignment.center,
          child: loading
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (icon != null) ...[
                      Icon(icon, size: 18, color: Colors.white),
                      const SizedBox(width: 8),
                    ],
                    Text(
                      text,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.4,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

class GhostButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final IconData? icon;
  final Color color;

  const GhostButton({
    super.key,
    required this.text,
    this.onPressed,
    this.icon,
    this.color = AppColors.text,
  });

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: icon == null ? const SizedBox.shrink() : Icon(icon, size: 16, color: color),
      label: Text(text, style: TextStyle(color: color, fontSize: 13, fontWeight: FontWeight.w600)),
      style: OutlinedButton.styleFrom(
        side: BorderSide(color: Colors.white.withValues(alpha: 0.14)),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}

class SectionHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? action;

  const SectionHeader({super.key, required this.title, this.subtitle, this.action});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Container(
            width: 4,
            height: 18,
            decoration: BoxDecoration(
              gradient: AppColors.brandGradient,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 10),
          Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          if (subtitle != null) ...[
            const SizedBox(width: 8),
            Text(subtitle!, style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
          ],
          const Spacer(),
          if (action != null) action!,
        ],
      ),
    );
  }
}

class StateChip extends StatelessWidget {
  final String label;
  final Color color;
  final bool filled;

  const StateChip({super.key, required this.label, required this.color, this.filled = false});

  factory StateChip.goods(String state) {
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
        color = AppColors.textMuted;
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
    return StateChip(label: label, color: color, filled: true);
  }

  factory StateChip.order(String state) {
    Color color;
    String label;
    switch (state) {
      case 'CONFIRM':
        color = AppColors.gold;
        label = '待支付';
        break;
      case 'PAID':
        color = AppColors.accent;
        label = '已支付';
        break;
      case 'FINISH':
        color = AppColors.success;
        label = '已完成';
        break;
      case 'CLOSED':
        color = AppColors.textMuted;
        label = '已关闭';
        break;
      default:
        color = AppColors.textMuted;
        label = '处理中';
    }
    return StateChip(label: label, color: color, filled: true);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: filled ? color.withValues(alpha: 0.14) : Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Text(
        label,
        style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w700),
      ),
    );
  }
}

class PriceText extends StatelessWidget {
  final double value;
  final double fontSize;
  final Color color;

  const PriceText(this.value, {super.key, this.fontSize = 18, this.color = AppColors.gold});

  @override
  Widget build(BuildContext context) {
    final text = value == value.roundToDouble() ? value.toStringAsFixed(0) : value.toStringAsFixed(2);
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(text: '¥', style: TextStyle(fontSize: fontSize * 0.6, color: color)),
          TextSpan(
            text: text,
            style: TextStyle(fontSize: fontSize, fontWeight: FontWeight.w800, color: color),
          ),
        ],
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  final String text;
  final IconData icon;
  final String? actionText;
  final VoidCallback? onAction;

  const EmptyState({
    super.key,
    this.text = '暂无数据',
    this.icon = Icons.inbox_outlined,
    this.actionText,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 60, horizontal: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 74,
              height: 74,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.04),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
              ),
              child: Icon(icon, size: 32, color: AppColors.textMuted),
            ),
            const SizedBox(height: 16),
            Text(text, style: const TextStyle(color: AppColors.textMuted, fontSize: 13)),
            if (actionText != null) ...[
              const SizedBox(height: 14),
              GhostButton(text: actionText!, onPressed: onAction),
            ],
          ],
        ),
      ),
    );
  }
}

class LabeledField extends StatelessWidget {
  final String label;
  final Widget child;
  final String? hint;

  const LabeledField({super.key, required this.label, required this.child, this.hint});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(label, style: const TextStyle(fontSize: 13, color: AppColors.textMuted)),
            if (hint != null) ...[
              const SizedBox(width: 6),
              Text(hint!, style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
            ],
          ],
        ),
        const SizedBox(height: 8),
        child,
      ],
    );
  }
}

class KeyValueRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const KeyValueRow(this.label, this.value, {super.key, this.valueColor});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 86,
            child: Text(label, style: const TextStyle(fontSize: 12.5, color: AppColors.textMuted)),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(fontSize: 12.5, color: valueColor ?? AppColors.text),
            ),
          ),
        ],
      ),
    );
  }
}

void showAppSheet(BuildContext context, Widget child) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => Container(
      constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.86),
      decoration: const BoxDecoration(
        color: AppColors.backgroundAlt,
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(top: false, child: child),
    ),
  );
}

class DemoBadge extends StatelessWidget {
  const DemoBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.gold.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.4)),
      ),
      child: const Text(
        '演示数据',
        style: TextStyle(fontSize: 10, color: AppColors.gold, fontWeight: FontWeight.w700),
      ),
    );
  }
}
