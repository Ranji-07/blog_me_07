import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:portfolio/core/app_navigation.dart';
import 'package:portfolio/core/app_theme.dart';
import 'package:portfolio/core/floating_section_nav.dart';
import 'package:portfolio/core/responsive.dart';
import 'package:portfolio/screens/about_page.dart';
import 'package:portfolio/screens/contact_page.dart';
import 'package:portfolio/screens/landing_page.dart';
import 'package:portfolio/screens/journey_page.dart';
import 'package:portfolio/screens/resume_dialog.dart';
import 'package:portfolio/services/about_motion_preference.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  static const String _brandLabel = String.fromEnvironment(
    'PORTFOLIO_NAME',
    defaultValue: 'Ranjith V P',
  );
  final _scrollController = ScrollController();
  final _landingScrollProgress = ValueNotifier<double>(0);
  final _sectionKeys = {
    PortfolioSection.landing: GlobalKey(),
    PortfolioSection.about: GlobalKey(),
    PortfolioSection.projects: GlobalKey(),
    PortfolioSection.contact: GlobalKey(),
  };

  PortfolioSection _current = PortfolioSection.landing;
  Map<String, dynamic>? _portfolioContent;
  Timer? _resumeSuccessTimer;
  bool _showResumeDone = false;
  bool _aboutPanelOpen = false;
  bool _projectSheetOpen = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_updateActiveSection);
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_updateActiveSection)
      ..dispose();
    _landingScrollProgress.dispose();
    _resumeSuccessTimer?.cancel();
    super.dispose();
  }

  void _cachePortfolioContent(Map<String, dynamic> content) {
    if (!mounted) return;
    setState(() => _portfolioContent = content);
  }

  void _updateActiveSection() {
    if (!mounted) return;
    final viewportHeight = MediaQuery.sizeOf(context).height;
    _landingScrollProgress.value = viewportHeight == 0
        ? 0
        : (_scrollController.offset / viewportHeight).clamp(0, 1).toDouble();
    final viewportTarget = MediaQuery.of(context).padding.top + 100;
    PortfolioSection nearest = _current;
    var closestDistance = double.infinity;
    for (final entry in _sectionKeys.entries) {
      final box = entry.value.currentContext?.findRenderObject() as RenderBox?;
      if (box == null) continue;
      final distance =
          (box.localToGlobal(Offset.zero).dy - viewportTarget).abs();
      if (distance < closestDistance) {
        closestDistance = distance;
        nearest = entry.key;
      }
    }
    if (nearest != _current) setState(() => _current = nearest);
  }

  Future<void> _scrollTo(PortfolioSection section) async {
    final target = _sectionKeys[section]?.currentContext;
    if (target == null) return;
    final box = target.findRenderObject();
    if (box is! RenderBox || !_scrollController.hasClients) return;
    // How far each heading sits below its section's top edge.
    final headingOffset = switch (section) {
      PortfolioSection.about => 48.0,
      PortfolioSection.projects => 32.0,
      PortfolioSection.contact => 32.0,
      PortfolioSection.landing => 0.0,
    };
    // Land each section heading about 22px below the floating navigation:
    // its safe-area top inset plus the 18px bar offset and 48px tall
    // buttons, minus the heading's own offset inside the section.
    final clear =
        MediaQuery.paddingOf(context).top + 18 + 48 + 22 - headingOffset;
    final sectionTop =
        _scrollController.offset + box.localToGlobal(Offset.zero).dy;
    final destination = (sectionTop - clear)
        .clamp(0.0, _scrollController.position.maxScrollExtent);
    if (prefersReducedMotion(context)) {
      _scrollController.jumpTo(destination);
      return;
    }
    await _scrollController.animateTo(
      destination,
      duration: const Duration(milliseconds: 520),
      curve: Curves.easeInOutCubic,
    );
  }

  Future<void> _openResume() => ResumePreviewDialog.show(
        context,
        onActionComplete: _showResumeSavedState,
      );

  void _showResumeSavedState() {
    _resumeSuccessTimer?.cancel();
    setState(() => _showResumeDone = true);
    _resumeSuccessTimer = Timer(const Duration(seconds: 5), () {
      if (mounted) setState(() => _showResumeDone = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = AppTheme.of(context);
    final isMobile = Responsive.isMobile(context);
    final showNavigation = _current != PortfolioSection.landing;
    final aboutContent = _portfolioContent?['about'];
    final loadedName = aboutContent is Map<String, dynamic>
        ? (aboutContent['name'] as String?)?.trim()
        : null;
    final brandLabel =
        loadedName == null || loadedName.isEmpty ? _brandLabel : loadedName;

    return Scaffold(
      backgroundColor: t.background,
      body: Stack(
        children: [
          LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              controller: _scrollController,
              physics: _aboutPanelOpen || _projectSheetOpen
                  ? const NeverScrollableScrollPhysics()
                  : null,
              child: Column(
                children: [
                  SizedBox(
                    key: _sectionKeys[PortfolioSection.landing],
                    height: constraints.maxHeight,
                    child: LandingScreen(
                      onEnter: () => _scrollTo(PortfolioSection.about),
                      onProjects: () => _scrollTo(PortfolioSection.projects),
                      onPortfolioContentLoaded: _cachePortfolioContent,
                      scrollProgress: _landingScrollProgress,
                    ),
                  ),
                  ValueListenableBuilder<double>(
                    valueListenable: _landingScrollProgress,
                    child: KeyedSubtree(
                      key: _sectionKeys[PortfolioSection.about],
                      child: AboutScreen(
                        cachedContent: _portfolioContent,
                        onPanelVisibilityChanged: (open) {
                          if (mounted) setState(() => _aboutPanelOpen = open);
                        },
                        onPageScrollHandoff: (delta) {
                          if (!_scrollController.hasClients) return;
                          final destination = (_scrollController.offset + delta)
                              .clamp(0.0,
                                  _scrollController.position.maxScrollExtent);
                          _scrollController.jumpTo(destination);
                        },
                      ),
                    ),
                    builder: (context, progress, child) => Opacity(
                      opacity: .76 + (.24 * progress),
                      child: Transform.translate(
                        offset: Offset(0, 18 * (1 - progress)),
                        child: child,
                      ),
                    ),
                  ),
                  KeyedSubtree(
                    key: _sectionKeys[PortfolioSection.projects],
                    child: JourneyPage(
                        cachedContent: _portfolioContent,
                        onProjectSheetVisibilityChanged: (open) {
                          if (mounted) setState(() => _projectSheetOpen = open);
                        }),
                  ),
                  ConstrainedBox(
                    key: _sectionKeys[PortfolioSection.contact],
                    // The section follows its content at every size, like
                    // mobile always has: no viewport-tall stretch, so no blank
                    // band below the footer on desktop or tablet.
                    constraints: const BoxConstraints(),
                    child: ContactScreen(cachedContent: _portfolioContent),
                  ),
                ],
              ),
            ),
          ),
          if (showNavigation)
            _BrandMark(
              label: brandLabel,
              onPressed: () => _scrollTo(PortfolioSection.landing),
            ),
          // Section jump links are retired (see floating_section_nav.dart):
          // the page scrolls as one flow. The branches stay wired so flipping
          // kSectionNavEnabled restores both bars instantly.
          if (kSectionNavEnabled && showNavigation && !isMobile)
            FloatingTopNav(
              current: _current,
              onSelect: _scrollTo,
              onResumeTap: _openResume,
            ),
          if (kSectionNavEnabled && showNavigation && isMobile)
            FloatingMobileNav(
              current: _current,
              onSelect: _scrollTo,
              onResumeTap: _openResume,
              showResumeDone: _showResumeDone,
            ),
          // Keep the blur inside the page route so the modal stays sharp.
          if (_projectSheetOpen)
            Positioned.fill(
                child: IgnorePointer(
                    child: ExcludeSemantics(
              child: BackdropFilter(
                  filter: ui.ImageFilter.blur(sigmaX: 6, sigmaY: 6),
                  child: const SizedBox.expand()),
            ))),
        ],
      ),
    );
  }
}

class _BrandMark extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  const _BrandMark({required this.label, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    final t = AppTheme.of(context);
    return Positioned(
      top: Responsive.isMobile(context) ? 22 : 28,
      left: Responsive.isMobile(context) ? 20 : 32,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: ColoredBox(
            color: t.background.withValues(alpha: .94),
            child: Tooltip(
              message: 'Back to Home',
              child: TextButton(
                onPressed: onPressed,
                style: TextButton.styleFrom(
                  minimumSize: const Size(48, 48),
                  foregroundColor: t.text,
                ),
                child: Text(label,
                    style: t.subheading.copyWith(
                      fontSize: Responsive.isMobile(context) ? 16 : null,
                      fontWeight: FontWeight.w700,
                    )),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
