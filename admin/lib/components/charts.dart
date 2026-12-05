import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class TrendBarChart extends StatelessWidget {
  final List<double> values;
  final List<String> labels;
  final double height;

  const TrendBarChart({
    super.key,
    required this.values,
    required this.labels,
    this.height = 190,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: height,
          width: double.infinity,
          child: CustomPaint(painter: _BarPainter(values), child: const SizedBox.expand()),
        ),
        const SizedBox(height: 10),
        Row(
          children: List.generate(labels.length, (i) {
            return Expanded(
              child: Text(
                labels[i],
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 10.5, color: AppColors.textMuted),
              ),
            );
          }),
        ),
      ],
    );
  }
}

class _BarPainter extends CustomPainter {
  final List<double> values;

  _BarPainter(this.values);

  @override
  void paint(Canvas canvas, Size size) {
    final maxValue = values.isEmpty ? 1.0 : values.reduce(math.max).clamp(1, double.infinity);
    final gridPaint = Paint()
      ..color = AppColors.border
      ..strokeWidth = 1;

    for (var i = 0; i <= 4; i++) {
      final y = size.height * i / 4;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    if (values.isEmpty) return;
    final count = values.length;
    final slot = size.width / count;
    final barWidth = math.min(26.0, slot * 0.42);
    final rect = RRect.fromRectAndRadius(Rect.zero, const Radius.circular(6));

    for (var i = 0; i < count; i++) {
      final ratio = (values[i] / maxValue).clamp(0.0, 1.0);
      final barHeight = (size.height - 8) * ratio;
      final left = slot * i + (slot - barWidth) / 2;
      final top = size.height - barHeight;
      final barRect = RRect.fromRectAndCorners(
        Rect.fromLTWH(left, top, barWidth, barHeight),
        topLeft: const Radius.circular(6),
        topRight: const Radius.circular(6),
      );
      final paint = Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF818CF8), Color(0xFF4F46E5)],
        ).createShader(Rect.fromLTWH(left, top, barWidth, barHeight));
      canvas.drawRRect(barRect, paint);
      canvas.drawRRect(rect, Paint());
    }
  }

  @override
  bool shouldRepaint(covariant _BarPainter oldDelegate) => oldDelegate.values != values;
}

class DonutSegment {
  final String label;
  final double value;
  final Color color;

  DonutSegment(this.label, this.value, this.color);
}

class DonutChart extends StatelessWidget {
  final List<DonutSegment> segments;
  final String centerLabel;
  final String centerValue;

  const DonutChart({
    super.key,
    required this.segments,
    required this.centerLabel,
    required this.centerValue,
  });

  @override
  Widget build(BuildContext context) {
    final total = segments.fold<double>(0, (sum, e) => sum + e.value);
    return Column(
      children: [
        SizedBox(
          height: 168,
          width: 168,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CustomPaint(
                size: const Size(168, 168),
                painter: _DonutPainter(segments: segments, total: total),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    centerValue,
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: AppColors.text),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    centerLabel,
                    style: const TextStyle(fontSize: 10.5, color: AppColors.textMuted),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 14,
          runSpacing: 8,
          alignment: WrapAlignment.center,
          children: segments.map((e) {
            return Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(color: e.color, shape: BoxShape.circle),
                ),
                const SizedBox(width: 5),
                Text(
                  '${e.label} ${e.value.toInt()}',
                  style: const TextStyle(fontSize: 10.5, color: AppColors.textMuted),
                ),
              ],
            );
          }).toList(),
        ),
      ],
    );
  }
}

class _DonutPainter extends CustomPainter {
  final List<DonutSegment> segments;
  final double total;

  _DonutPainter({required this.segments, required this.total});

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(14, 14, size.width - 28, size.height - 28);
    final background = Paint()
      ..color = AppColors.border
      ..style = PaintingStyle.stroke
      ..strokeWidth = 16;
    canvas.drawArc(rect, 0, math.pi * 2, false, background);

    if (total <= 0) return;
    var start = -math.pi / 2;
    for (final segment in segments) {
      if (segment.value <= 0) continue;
      final sweep = math.pi * 2 * (segment.value / total);
      final paint = Paint()
        ..color = segment.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 16
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(rect, start + 0.03, math.max(sweep - 0.06, 0), false, paint);
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutPainter oldDelegate) =>
      oldDelegate.segments != segments || oldDelegate.total != total;
}
