import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/material.dart';
import 'package:portfolio/common/social/social_links.dart';
import 'package:portfolio/core/app_theme.dart';
import 'package:portfolio/core/responsive.dart';

import 'hero_background.dart';
import 'identity_block.dart';
import 'landing_button.dart';
import 'landing_content.dart';
import 'landing_entrance.dart';
import 'landing_resume_button.dart';
import 'typewriter_cursor.dart';

class LandingLayout extends StatelessWidget {
  final LandingContent content;
  final int roleIndex;
  final int visibleCharacters;
  final bool animateIntro;
  final bool reducedMotion;
  final ValueListenable<double> scrollProgress;
  final VoidCallback onExplore;
  final VoidCallback onProjects;

  const LandingLayout({
    super.key,
    required this.content,
    required this.roleIndex,
    required this.visibleCharacters,
    required this.animateIntro,
    required this.reducedMotion,
    required this.scrollProgress,
    required this.onExplore,
    required this.onProjects,
  });

  @override
  Widget build(BuildContext context) {
    final t = AppTheme.of(context);
    final isMobile = Responsive.isMobile(context);
    final horizontal = isMobile ? 20.0 : 34.0;
    final headerHorizontal =
        isMobile && MediaQuery.sizeOf(context).width < 380 ? 12.0 : horizontal;
    final displayRoles = content.displayRoles;
    final currentRole = displayRoles.isEmpty ? '' : displayRoles[roleIndex];
    final visibleRole = currentRole.substring(
      0,
      visibleCharacters.clamp(0, currentRole.length),
    );
    final roleFontSize = (content.roleFontSize ?? 32)
        .clamp(isMobile ? 28 : 40, isMobile ? 36 : 58)
        .toDouble();

    return Stack(
      key: const ValueKey('landing-content'),
      children: [
        ValueListenableBuilder<double>(
          valueListenable: scrollProgress,
          builder: (context, progress, _) => Positioned.fill(
            child: Transform.translate(
              offset: Offset(0, -28 * progress),
              child: Opacity(
                opacity: 1 - (progress * .30),
                child: HeroBackground(
                  imageAsset: content.heroBackgroundAsset,
                  imageUrl: _absoluteImageUrl(content.heroBackgroundUrl),
                  animateIntro: animateIntro,
                ),
              ),
            ),
          ),
        ),
        Positioned(
          top: isMobile ? 12 : 24,
          left: headerHorizontal,
          child: LandingEntrance(
            animate: animateIntro,
            start: .24,
            end: .43,
            offsetY: 12,
            child: IdentityBlock(
              name: content.name,
              avatarUrl: _absoluteImageUrl(content.avatarUrl),
              fontFamily: content.nameFontFamily ?? 'Outfit',
              fontSize: ((content.nameFontSize ?? 20) + (isMobile ? 2 : 3))
                  .clamp(18, 30)
                  .toDouble(),
              fontWeight:
                  (content.nameFontWeight ?? 600).clamp(100, 900).toDouble(),
            ),
          ),
        ),
        Positioned(
          top: isMobile ? 12 : 24,
          right: headerHorizontal,
          child: LandingEntrance(
            animate: animateIntro,
            start: .24,
            end: .43,
            offsetY: 12,
            child: const LandingResumeButton(),
          ),
        ),
        ValueListenableBuilder<double>(
          valueListenable: scrollProgress,
          builder: (context, progress, _) => Align(
            alignment:
                Alignment(isMobile ? -0.78 : -0.7, isMobile ? -0.08 : -0.12),
            child: Transform.translate(
              offset: Offset(0, -16 * progress),
              child: Opacity(
                opacity: 1 - (progress * .46),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: horizontal),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: isMobile ? 400 : 630),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        LandingEntrance(
                          animate: animateIntro,
                          start: .33,
                          end: .60,
                          offsetY: 12,
                          child: Text(
                            "Hello, I'm a",
                            style: t.subheading.copyWith(
                              color: t.textMuted,
                              fontSize: isMobile ? 19 : 24,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        LandingEntrance(
                          animate: animateIntro,
                          start: .52,
                          end: .72,
                          offsetY: 10,
                          child: SizedBox(
                            // Fixed two-line box: the role may type and wrap
                            // freely inside it, but the introduction line
                            // above can never shift.
                            height: roleFontSize * 2.3,
                            child: RichText(
                              maxLines: 2,
                              overflow: TextOverflow.clip,
                              text: TextSpan(
                                style: t.display.copyWith(
                                  fontSize: roleFontSize,
                                  fontWeight: FontWeight.w700,
                                  color: t.text,
                                  height: 1.04,
                                ),
                                children: [
                                  TextSpan(text: visibleRole),
                                  WidgetSpan(
                                    alignment: PlaceholderAlignment.middle,
                                    child: TypewriterCursor(
                                      fontSize: roleFontSize,
                                      animate: !reducedMotion,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        if (content.valueStatement.trim().isNotEmpty) ...[
                          const SizedBox(height: AppSpacing.md),
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 520),
                            child: Text(
                              content.valueStatement,
                              textAlign: TextAlign.start,
                              style: t.body.copyWith(
                                fontSize: isMobile ? 15 : 17,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        Positioned(
          left: isMobile ? horizontal : 34,
          right: isMobile ? horizontal : null,
          // Social icons sit close to the bottom edge, clear of the device's
          // gesture/navigation area; the buttons follow 10px above them.
          bottom: isMobile ? 12 + MediaQuery.paddingOf(context).bottom : 28,
          child: LandingEntrance(
            animate: animateIntro,
            start: .78,
            end: 1,
            offsetY: 10,
            child: ContactLinksSection(
              email: content.email,
              githubUrl: content.githubUrl,
              linkedinUrl: content.linkedinUrl,
              spacing: 20,
            ),
          ),
        ),
        Positioned(
          right: horizontal,
          left: isMobile ? horizontal : null,
          bottom: isMobile
              ? 12 + MediaQuery.paddingOf(context).bottom + 56 + 10
              : 28,
          child: LandingEntrance(
            animate: animateIntro,
            start: .66,
            end: .86,
            offsetY: 12,
            child: isMobile
                ? Row(
                    children: [
                      Expanded(
                        child: LandingButton(
                          label: 'Explore Portfolio',
                          outlined: true,
                          compact: true,
                          onPressed: onExplore,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: LandingButton(
                          label: 'View Projects',
                          icon: Icons.arrow_forward_rounded,
                          outlined: true,
                          compact: true,
                          onPressed: onProjects,
                        ),
                      ),
                    ],
                  )
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      LandingButton(
                        label: 'Explore Portfolio',
                        outlined: true,
                        onPressed: onExplore,
                      ),
                      const SizedBox(width: 16),
                      LandingButton(
                        label: 'View Projects',
                        icon: Icons.arrow_forward_rounded,
                        outlined: true,
                        onPressed: onProjects,
                      ),
                    ],
                  ),
          ),
        ),
      ],
    );
  }

  String? _absoluteImageUrl(String value) {
    if (value.trim().isEmpty) return null;
    final uri = Uri.tryParse(value);
    return uri != null && uri.hasScheme ? uri.toString() : null;
  }
}
