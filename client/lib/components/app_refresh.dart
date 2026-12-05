import 'dart:math' as math;

import 'package:flutter/cupertino.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Web/桌面端允许鼠标拖拽滚动，便于触发下拉刷新
class AppScrollBehavior extends MaterialScrollBehavior {
  const AppScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => const {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.stylus,
        PointerDeviceKind.invertedStylus,
        PointerDeviceKind.trackpad,
      };
}

/// 统一的下拉刷新容器：使用品牌色缓冲圈
class AppRefresh extends StatelessWidget {
  final Future<void> Function() onRefresh;
  final List<Widget> slivers;

  const AppRefresh({super.key, required this.onRefresh, required this.slivers});

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
      slivers: [
        CupertinoSliverRefreshControl(
          onRefresh: onRefresh,
          refreshTriggerPullDistance: 82,
          refreshIndicatorExtent: 68,
          builder: (
            context,
            refreshState,
            pulledExtent,
            refreshTriggerPullDistance,
            refreshIndicatorExtent,
          ) {
            return RefreshBufferIndicator(
              refreshState: refreshState,
              pulledExtent: pulledExtent,
              refreshTriggerPullDistance: refreshTriggerPullDistance,
              refreshIndicatorExtent: refreshIndicatorExtent,
            );
          },
        ),
        ...slivers,
      ],
    );
  }
}

class RefreshBufferIndicator extends StatefulWidget {
  final RefreshIndicatorMode refreshState;
  final double pulledExtent;
  final double refreshTriggerPullDistance;
  final double refreshIndicatorExtent;

  const RefreshBufferIndicator({
    super.key,
    required this.refreshState,
    required this.pulledExtent,
    required this.refreshTriggerPullDistance,
    required this.refreshIndicatorExtent,
  });

  @override
  State<RefreshBufferIndicator> createState() => _RefreshBufferIndicatorState();
}

class _RefreshBufferIndicatorState extends State<RefreshBufferIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  @override
  void initState() {
    super.initState();
    if (widget.refreshState == RefreshIndicatorMode.refresh) {
      _controller.repeat();
    }
  }

  @override
  void didUpdateWidget(covariant RefreshBufferIndicator oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.refreshState == RefreshIndicatorMode.refresh) {
      if (!_controller.isAnimating) _controller.repeat();
    } else if (_controller.isAnimating) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  double get _progress {
    if (widget.refreshTriggerPullDistance <= 0) return 0;
    return (widget.pulledExtent / widget.refreshTriggerPullDistance).clamp(0.0, 1.0);
  }

  String get _label {
    switch (widget.refreshState) {
      case RefreshIndicatorMode.drag:
        return '下拉刷新';
      case RefreshIndicatorMode.armed:
        return '松开刷新';
      case RefreshIndicatorMode.refresh:
        return '正在刷新';
      case RefreshIndicatorMode.done:
        return '刷新完成';
      case RefreshIndicatorMode.inactive:
        return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.refreshState;
    final done = state == RefreshIndicatorMode.done;
    final active = state == RefreshIndicatorMode.refresh;
    final color = done ? AppColors.success : AppColors.accent;

    return SizedBox(
      height: widget.refreshIndicatorExtent,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final available = constraints.maxHeight;
          if (available < 16) return const SizedBox.shrink();
          final compact = available < 46;
          final ringSize = compact ? 16.0 : 26.0;
          return Center(
            child: AnimatedOpacity(
              opacity: _label.isEmpty ? 0 : 1,
              duration: const Duration(milliseconds: 120),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: ringSize,
                    height: ringSize,
                    child: done
                        ? Icon(Icons.check_rounded, size: ringSize * 0.7, color: color)
                        : AnimatedBuilder(
                            animation: _controller,
                            builder: (context, _) {
                              final rotation = active
                                  ? _controller.value * math.pi * 2
                                  : _progress * math.pi * 2 * 1.2;
                              return CustomPaint(
                                painter: _BufferRingPainter(rotation: rotation, color: color),
                              );
                            },
                          ),
                  ),
                  if (!compact && _label.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      _label,
                      style: TextStyle(
                        fontSize: 10,
                        color: done ? color : AppColors.textMuted,
                        fontWeight: FontWeight.w500,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _BufferRingPainter extends CustomPainter {
  final double rotation;
  final Color color;

  _BufferRingPainter({required this.rotation, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.width / 2 - 3;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final background = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..color = Colors.white.withValues(alpha: 0.08);
    canvas.drawCircle(center, radius, background);

    const sweep = math.pi * 1.45;

    final glow = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5.2
      ..strokeCap = StrokeCap.round
      ..color = color.withValues(alpha: 0.22)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
    canvas.drawArc(rect, rotation, sweep, false, glow);

    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round
      ..shader = SweepGradient(
        colors: [color.withValues(alpha: 0.15), AppColors.primary, color],
        transform: GradientRotation(rotation),
      ).createShader(rect);
    canvas.drawArc(rect, rotation, sweep, false, ring);
  }

  @override
  bool shouldRepaint(covariant _BufferRingPainter oldDelegate) {
    return oldDelegate.rotation != rotation || oldDelegate.color != color;
  }
}
