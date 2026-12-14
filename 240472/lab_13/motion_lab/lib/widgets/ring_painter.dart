import 'dart:math' as math;
import 'package:flutter/material.dart';

class RingPainter extends CustomPainter {
  RingPainter(this.progress, {this.color = Colors.teal});

  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2 - 10;
    const strokeWidth = 12.0;

    final bgPaint = Paint()
      ..color = Colors.grey.shade300
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    final fgPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, bgPaint);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress.clamp(0.0, 1.0),
      false,
      fgPaint,
    );
  }

  @override
  bool shouldRepaint(RingPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.color != color;
}

class LoadingDotsPainter extends CustomPainter {
  LoadingDotsPainter(this.progress, {this.color = Colors.teal})
      : super(repaint: progress);

  final Animation<double> progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final spacing = size.width / 4;

    for (var i = 0; i < 3; i++) {
      final scale = 0.5 + 0.5 * math.sin((progress.value + i / 3) * 2 * math.pi);
      final radius = 6 + 6 * scale;
      canvas.drawCircle(
        Offset(spacing * (i + 1), size.height / 2),
        radius,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(LoadingDotsPainter oldDelegate) =>
      oldDelegate.color != color;
}