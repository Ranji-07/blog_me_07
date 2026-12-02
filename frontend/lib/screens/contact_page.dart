import 'dart:async';

import 'package:flutter/material.dart';
import 'package:portfolio/common/loading/section_skeletons.dart';
import 'package:portfolio/common/layout/contact_layout.dart';
import 'package:portfolio/common/social/social_links.dart';
import 'package:portfolio/common/widgets/section_load_error.dart';
import 'package:portfolio/core/app_theme.dart';
import 'package:portfolio/core/responsive.dart';
import 'package:portfolio/models/json_read.dart';
import 'package:portfolio/services/about_motion_preference.dart';
import 'package:portfolio/services/portfolio_api.dart';
import 'package:portfolio/screens/resume_dialog.dart';

class ContactScreen extends StatefulWidget {
  final Map<String, dynamic>? cachedContent;

  const ContactScreen({super.key, this.cachedContent});

  @override
  State<ContactScreen> createState() => _ContactScreenState();
}

class _ContactScreenState extends State<ContactScreen> {
  late Future<_ContactPageContent> _contentFuture;

  @override
  void initState() {
    super.initState();
    _contentFuture = _loadContent();
  }

  Future<_ContactPageContent> _loadContent() async {
    final decoded = widget.cachedContent ?? await PortfolioApi.fetchAll();
    final about = readMap(decoded['about']);
    final contact = readMap(decoded['contact']);
    final social = readMap(contact['social']);
    final footer = readMap(contact['footer']);
    return _ContactPageContent(
      ownerName: readString(about['name']),
      availability: readString(about['availability'], 'open'),
      email: readString(contact['email']),
      githubUrl: readString(social['github']),
      linkedinUrl: readString(social['linkedin']),
      buildYear: readInt(footer['build_year']),
      builtWith: readString(footer['built_with']),
      appVersion: readString(footer['app_version']),
      footerNote: readString(footer['note']),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = AppTheme.of(context);
    final isMobile = Responsive.isMobile(context);
    final padding = isMobile ? AppSpacing.md : AppSpacing.xxl;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final titleSize = Responsive.value<double>(
      context,
      mobile: 24,
      tablet: 28,
      desktop: 44,
    );

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [t.background, t.surface, t.background],
        ),
      ),
      child: FutureBuilder<_ContactPageContent>(
        future: _contentFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const ContactSectionSkeleton();
          }
          if (snapshot.hasError || !snapshot.hasData) {
            return SectionLoadError(
                message: 'Unable to load contact details right now.',
                onRetry: () => setState(() => _contentFuture = _loadContent()));
          }

          final content = snapshot.data!;
          return SafeArea(
            top: false,
            left: false,
            right: false,
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      padding,
                      isMobile ? 32 : 128,
                      padding,
                      isMobile ? AppSpacing.md : AppSpacing.xxl,
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1160),
                        child: ContactLayout(
                          heading: Semantics(
                              header: true,
                              child: Text("Let's Build Something",
                                  style: t.display.copyWith(
                                      color: t.button, fontSize: titleSize))),
                          status:
                              _StatusResume(availability: content.availability),
                          copy: _ContactCopy(isMobile: isMobile),
                          artwork: const _ContactKeyboard(),
                          actions: ContactLinksSection(
                            email: content.email,
                            githubUrl: content.githubUrl,
                            linkedinUrl: content.linkedinUrl,
                            spacing: isMobile ? 4 : 8,
                            compact: isMobile,
                            evenlySpaced: true,
                            onResumeTap: () =>
                                ResumePreviewDialog.show(context),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Padding(
                      padding: EdgeInsets.fromLTRB(padding, AppSpacing.md,
                          padding, AppSpacing.md + bottomInset),
                      child: ContactFooterLine(
                        ownerName: content.ownerName,
                        buildYear: content.buildYear,
                        builtWith: content.builtWith,
                        appVersion: content.appVersion,
                        note: content.footerNote,
                        fontSize: isMobile ? 10.5 : 11.5,
                      )),
                ]),
          );
        },
      ),
    );
  }
}

class _ContactKeyboard extends StatelessWidget {
  const _ContactKeyboard();

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
          child: IgnorePointer(
        child: Center(
          child: SizedBox.expand(
              child: ShaderMask(
            blendMode: BlendMode.dstIn,
            shaderCallback: (bounds) => const RadialGradient(
              radius: .72,
              colors: [Colors.white, Colors.white, Colors.transparent],
              stops: [0, .65, 1],
            ).createShader(bounds),
            child: Image.asset('assets/about_keyboard_orange.jpg',
                fit: BoxFit.contain, excludeFromSemantics: true),
          )),
        ),
      ));
}

class _ContactCopy extends StatelessWidget {
  final bool isMobile;
  const _ContactCopy({required this.isMobile});

  @override
  Widget build(BuildContext context) {
    final t = AppTheme.of(context);
    final style = t.body.copyWith(fontSize: isMobile ? 13 : 16, height: 1.6);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Have an idea, opportunity, or project to discuss?', style: style),
      const SizedBox(height: AppSpacing.xs),
      Text(
          'I’m open to full-time roles, collaborations, and practical AI work. Let’s talk.',
          style: style),
    ]);
  }
}

class _ContactPageContent {
  final String ownerName;
  final String availability;
  final String email;
  final String githubUrl;
  final String linkedinUrl;
  final int? buildYear;
  final String builtWith;
  final String appVersion;
  final String footerNote;

  const _ContactPageContent({
    required this.ownerName,
    required this.availability,
    required this.email,
    required this.githubUrl,
    required this.linkedinUrl,
    required this.buildYear,
    required this.builtWith,
    required this.appVersion,
    required this.footerNote,
  });
}

/// Pulsing availability badge; Resume is a separate action below the copy.
class _StatusResume extends StatefulWidget {
  final String availability;

  const _StatusResume({required this.availability});

  @override
  State<_StatusResume> createState() => _StatusResumeState();
}

class _StatusResumeState extends State<_StatusResume>
    with SingleTickerProviderStateMixin, ReducedMotionState {
  late final AnimationController _pulse;
  Timer? _pulseTimer;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
    // One gentle pulse every 2 seconds; the guard below keeps the dot
    // completely static when reduced motion is preferred.
    _pulseTimer = Timer.periodic(const Duration(seconds: 2), (_) {
      if (mounted && !reduceMotion) {
        _pulse.forward(from: 0);
      }
    });
  }

  @override
  void dispose() {
    _pulse.dispose();
    _pulseTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppTheme.of(context);
    final (color, label) = switch (widget.availability) {
      'freelance' => (t.button, 'Available for Freelance'),
      'unavailable' => (AppColors.danger, 'Not Available'),
      _ => (AppColors.success, 'Open to Work'),
    };
    final mobile = Responsive.isMobile(context);
    final narrowMobile = mobile && MediaQuery.sizeOf(context).width < 380;
    final dotSize = mobile ? 8.0 : 10.0;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          label: label,
          child: FadeTransition(
            opacity: TweenSequence<double>([
              TweenSequenceItem(tween: Tween(begin: 1.0, end: .55), weight: 45),
              TweenSequenceItem(tween: Tween(begin: .55, end: 1.0), weight: 55),
            ]).animate(_pulse),
            child: ScaleTransition(
              scale: TweenSequence<double>([
                TweenSequenceItem(
                    tween: Tween(begin: 1.0, end: 1.14), weight: 45),
                TweenSequenceItem(
                    tween: Tween(begin: 1.14, end: 1.0), weight: 55),
              ]).animate(_pulse),
              child: Container(
                width: dotSize,
                height: dotSize,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
            child: Text(
          label,
          style: t.label.copyWith(
            color: t.text,
            fontSize: narrowMobile ? 10.5 : (mobile ? 11 : 12),
            fontWeight: FontWeight.w500,
            letterSpacing: 0,
            height: 1.3,
          ),
        )),
      ],
    );
  }
}
