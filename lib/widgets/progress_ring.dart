import 'dart:math';
import 'package:flutter/material.dart';

/// Segmented circular progress ring inspired by Slide 7 of the presentation deck.
class ProgressRing extends StatelessWidget {
  final double progress;
  final double size;
  final String label;
  final String sublabel;

  const ProgressRing({
    super.key,
    required this.progress,
    this.size = 92,
    required this.label,
    required this.sublabel,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _SegmentedRingPainter(
          progress: progress.clamp(0.0, 1.0),
          activeColor: scheme.secondary,
          trackColor: Colors.white.withValues(alpha: 0.22),
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                sublabel,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.85),
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SegmentedRingPainter extends CustomPainter {
  final double progress;
  final Color activeColor;
  final Color trackColor;

  _SegmentedRingPainter({
    required this.progress,
    required this.activeColor,
    required this.trackColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const segments = 20;
    const gap = 0.09;
    final sweepPerSeg = (2 * pi) / segments;
    final stroke = size.width * 0.085;
    final rect = Rect.fromLTWH(
      stroke / 2,
      stroke / 2,
      size.width - stroke,
      size.height - stroke,
    );

    final activeCount = (progress * segments).round();

    for (int i = 0; i < segments; i++) {
      final paint = Paint()
        ..color = i < activeCount ? activeColor : trackColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round;

      final startAngle = -pi / 2 + i * sweepPerSeg + gap / 2;
      canvas.drawArc(rect, startAngle, sweepPerSeg - gap, false, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _SegmentedRingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.activeColor != activeColor ||
        oldDelegate.trackColor != trackColor;
  }
}
