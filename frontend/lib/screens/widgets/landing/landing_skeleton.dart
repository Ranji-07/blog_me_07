import 'package:flutter/material.dart';
import 'package:portfolio/common/loading/section_skeletons.dart';
import 'package:portfolio/common/loading/shimmer_box.dart';
import 'package:portfolio/core/app_theme.dart';
import 'package:portfolio/core/responsive.dart';

class LandingSkeleton extends StatelessWidget {
  const LandingSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final isMobile = Responsive.isMobile(context);
    final horizontal = isMobile ? 20.0 : 34.0;
    return SectionSkeleton(builder: (context, shimmer) {
      ShimmerBox box(double width, double height,
              {bool circle = false, double radius = AppRadius.sm}) =>
          ShimmerBox(
            width: width,
            height: height,
            circle: circle,
            radius: radius,
            animation: shimmer,
          );
      return Stack(
        key: const ValueKey('landing-skeleton'),
        children: [
          Positioned(
            top: isMobile ? 18 : 26,
            left: horizontal,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                box(44, 44, circle: true),
                const SizedBox(width: 12),
                box(160, 22),
              ],
            ),
          ),
          Positioned(
            top: isMobile ? 72 : 26,
            left: isMobile ? horizontal : null,
            right: isMobile ? null : horizontal,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                box(10, 10, circle: true),
                const SizedBox(width: 8),
                box(100, 18),
                const SizedBox(width: 20),
                box(24, 24, radius: AppRadius.sm),
              ],
            ),
          ),
          Positioned(
            top: isMobile ? 220 : 250,
            left: horizontal,
            right: horizontal,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                box(280, 36),
                const SizedBox(height: 18),
                box(300, 16),
                const SizedBox(height: 8),
                box(240, 16),
              ],
            ),
          ),
          Positioned(
            left: isMobile ? horizontal : 34,
            right: isMobile ? horizontal : null,
            bottom: isMobile ? 20 : 28,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                box(32, 32, circle: true),
                const SizedBox(width: 20),
                box(32, 32, circle: true),
                const SizedBox(width: 20),
                box(32, 32, circle: true),
              ],
            ),
          ),
          Positioned(
            right: horizontal,
            left: isMobile ? horizontal : null,
            bottom: isMobile ? 92 : 28,
            child: Wrap(
              spacing: 16,
              runSpacing: 12,
              children: [
                box(180, 52, radius: AppRadius.full),
                box(180, 52, radius: AppRadius.full),
              ],
            ),
          ),
        ],
      );
    });
  }
}
