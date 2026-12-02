import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/animation.dart';
import 'package:flutter/foundation.dart' show listEquals;

/// Horizontal layout of the journey strip: the node centers along the curve,
/// where the floating detail card anchors, and how wide the gap in the dotted
/// path opens when a node is active.
class JourneyLayout {
  final double width;
  final List<double> centers;
  final double cardCenter;
  final double gapWidth;

  const JourneyLayout(
      this.width, this.centers, this.cardCenter, this.gapWidth);

  // Value equality lets TimelinePainter.shouldRepaint skip the dashed-path
  // rebuild when a rebuild produces the same geometry.
  @override
  bool operator ==(Object other) =>
      other is JourneyLayout &&
      other.width == width &&
      other.cardCenter == cardCenter &&
      other.gapWidth == gapWidth &&
      listEquals(other.centers, centers);

  @override
  int get hashCode =>
      Object.hash(width, cardCenter, gapWidth, Object.hashAll(centers));

  factory JourneyLayout.closed(double width, int count, int lastSelected) {
    final centers = List.generate(count, (i) => width * (i + .5) / count);
    return JourneyLayout(
        width, centers, centers[lastSelected.clamp(0, count - 1)], 0);
  }

  factory JourneyLayout.open(
      double baseWidth, int count, int selected, double cardWidth) {
    final gap = cardWidth + 32;
    final width = math.max(baseWidth, (count - 1) * 136.0 + gap + 48);
    final leftCount = selected;
    final rightCount = count - selected - 1;
    final minimum = leftCount * 136 + gap / 2 + 24;
    final maximum = width - rightCount * 136 - gap / 2 - 24;
    final center =
        (baseWidth * (selected + .5) / count).clamp(minimum, maximum);
    final leftEnd = center - gap / 2;
    final rightStart = center + gap / 2;
    return JourneyLayout(
        width,
        List.generate(count, (i) {
          if (i < selected) return leftEnd * (i + .5) / leftCount;
          if (i > selected) {
            return rightStart +
                (width - rightStart) * (i - selected - .5) / rightCount;
          }
          return center;
        }),
        center,
        gap);
  }
}

class JourneyLayoutTween extends Tween<JourneyLayout> {
  JourneyLayoutTween(
      {required JourneyLayout begin, required JourneyLayout end})
      : super(begin: begin, end: end);

  @override
  JourneyLayout lerp(double t) => JourneyLayout(
        lerpDouble(begin!.width, end!.width, t)!,
        List.generate(
            end!.centers.length,
            (i) => lerpDouble(
                i < begin!.centers.length ? begin!.centers[i] : end!.centers[i],
                end!.centers[i],
                t)!),
        lerpDouble(begin!.cardCenter, end!.cardCenter, t)!,
        lerpDouble(begin!.gapWidth, end!.gapWidth, t)!,
      );
}

/// The vertical position of node [index] on the gentle snake curve.
double journeyNodeY(int index, int count) =>
    72 + (count < 2 ? 0 : math.sin(index / (count - 1) * math.pi * 2) * 13);
