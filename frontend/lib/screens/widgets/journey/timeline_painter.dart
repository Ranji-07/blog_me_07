import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'journey_layout.dart';

/// Draws the journey line as one smooth horizontal cubic Bézier through the
/// node centers, dashed along the curve's own metrics: 2px dashes with 8px
/// gaps. When a detail card is open the path is clipped around the gap so
/// the line reads as cut at the active node, with accent endpoints marking
/// the opening even before the card has arrived.
class TimelinePainter extends CustomPainter {
  final JourneyLayout layout;
  final Color lineColor;
  final Color accent;
  final int? selected;

  const TimelinePainter({
    required this.layout,
    required this.lineColor,
    required this.accent,
    required this.selected,
  });

  Path _buildPath(Size size) {
    final path = Path()..moveTo(0, 72);
    var previous = const Offset(0, 72);
    for (var i = 0; i < layout.centers.length; i++) {
      final next =
          Offset(layout.centers[i], journeyNodeY(i, layout.centers.length));
      final middle = (previous.dx + next.dx) / 2;
      path.cubicTo(middle, previous.dy, middle, next.dy, next.dx, next.dy);
      previous = next;
    }
    path.cubicTo((previous.dx + size.width) / 2, previous.dy,
        (previous.dx + size.width) / 2, 72, size.width, 72);
    return path;
  }

  void _drawDotted(Canvas canvas, Path path, Paint paint) {
    for (final metric in path.computeMetrics()) {
      var start = 0.0;
      while (start < metric.length) {
        final end = math.min(start + 2, metric.length);
        canvas.drawPath(metric.extractPath(start, end), paint);
        start = end + 8;
      }
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    final path = _buildPath(size);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3
      ..strokeCap = StrokeCap.round
      ..color = lineColor;
    if (layout.gapWidth < 1) {
      _drawDotted(canvas, path, paint);
      return;
    }
    final left = layout.cardCenter - layout.gapWidth / 2;
    final right = layout.cardCenter + layout.gapWidth / 2;
    for (final rect in [
      Rect.fromLTWH(0, 0, left, size.height),
      Rect.fromLTWH(right, 0, size.width - right, size.height)
    ]) {
      canvas.save();
      canvas.clipRect(rect);
      _drawDotted(canvas, path, paint);
      canvas.restore();
    }
    final y = journeyNodeY(selected ?? 0, layout.centers.length);
    canvas.drawCircle(Offset(left, y), 3, Paint()..color = accent);
    canvas.drawCircle(Offset(right, y), 3, Paint()..color = accent);
  }

  @override
  bool shouldRepaint(covariant TimelinePainter old) =>
      old.layout != layout ||
      old.lineColor != lineColor ||
      old.accent != accent ||
      old.selected != selected;
}
