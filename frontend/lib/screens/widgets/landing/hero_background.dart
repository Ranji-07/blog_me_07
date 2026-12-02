import 'package:flutter/material.dart';
import 'package:portfolio/core/app_theme.dart';
import 'package:portfolio/core/responsive.dart';

class HeroImageConfig {
  HeroImageConfig._();

  /// Override with `--dart-define=HERO_BACKGROUND_ASSET=assets/your-image.png`.
  static const String defaultBackgroundAsset = String.fromEnvironment(
    'HERO_BACKGROUND_ASSET',
    defaultValue: 'assets/hero_portrait.jpg',
  );
}

class HeroBackground extends StatelessWidget {
  final String imageAsset;
  final String? imageUrl;
  final bool animateIntro;

  const HeroBackground({
    super.key,
    required this.imageAsset,
    required this.imageUrl,
    required this.animateIntro,
  });

  @override
  Widget build(BuildContext context) {
    final t = AppTheme.of(context);
    final isMobile = Responsive.isMobile(context);
    final image = imageUrl == null
        ? Image.asset(
            imageAsset.trim().isEmpty
                ? HeroImageConfig.defaultBackgroundAsset
                : imageAsset,
            fit: BoxFit.cover,
            // A missing configured asset falls back to the default hero,
            // mirroring the network image failure path.
            errorBuilder: (_, __, ___) => Image.asset(
              HeroImageConfig.defaultBackgroundAsset,
              fit: BoxFit.cover,
            ),
          )
        : Image.network(
            imageUrl!,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Image.asset(
              HeroImageConfig.defaultBackgroundAsset,
              fit: BoxFit.cover,
            ),
          );
    return IgnorePointer(
      child: TweenAnimationBuilder<double>(
        duration:
            animateIntro ? const Duration(milliseconds: 650) : Duration.zero,
        tween: Tween(begin: animateIntro ? 0.0 : 1.0, end: 1),
        builder: (context, progress, child) => Opacity(
          opacity: progress,
          child: Transform.scale(
            scale: 1.03 - (.03 * Curves.easeOutCubic.transform(progress)),
            child: child,
          ),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            ColoredBox(color: t.background),
            Positioned.fill(
              child: Align(
                alignment: isMobile
                    ? const Alignment(0.52, -0.08)
                    : Alignment.centerRight,
                child: SizedBox.expand(child: image),
              ),
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [
                    Colors.black.withValues(alpha: 0.96),
                    Colors.black.withValues(alpha: isMobile ? 0.62 : 0.18),
                    Colors.black.withValues(alpha: 0.28),
                  ],
                  stops: const [0, 0.56, 1],
                ),
              ),
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.22),
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.54),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
