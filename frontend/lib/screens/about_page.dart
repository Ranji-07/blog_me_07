import 'package:flutter/material.dart';
import 'package:portfolio/common/loading/section_skeletons.dart';
import 'package:portfolio/common/widgets/section_load_error.dart';
import 'package:portfolio/core/app_theme.dart';
import 'package:portfolio/models/about_profile.dart';
import 'package:portfolio/services/portfolio_api.dart';
import 'package:portfolio/services/about_scroll_lock.dart';
import 'package:portfolio/services/about_motion_preference.dart';
import 'widgets/about/about_panel_controller.dart';
import 'widgets/about/about_floating_panel.dart';
import 'widgets/about/core_stack_honeycomb.dart';
import 'widgets/about/core_stack_icons.dart';
import 'widgets/about/skills_card_stack.dart';
import 'widgets/about/skills_summary_line.dart';
import 'widgets/about/skills_terminal.dart';
import 'widgets/about/technology_icon.dart';
import 'widgets/work/projects/project_deck_style.dart';

class AboutScreen extends StatefulWidget {
  final Map<String, dynamic>? cachedContent;
  final ValueChanged<bool>? onPanelVisibilityChanged;
  final ValueChanged<double>? onPageScrollHandoff;
  const AboutScreen(
      {super.key,
      this.cachedContent,
      this.onPanelVisibilityChanged,
      this.onPageScrollHandoff});
  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> with WidgetsBindingObserver {
  final _panel = AboutPanelController();
  final _motionPreference = createAboutMotionPreference();
  final _terminalScroll = SkillsScrollController();
  final _terminalSlot = GlobalKey();
  final _mobileContentKey = GlobalKey();
  final _biographyFocus = FocusNode(debugLabel: 'Read more about me');
  final _terminalFocus = FocusNode(debugLabel: 'Expand skills terminal');
  final _allSkillsFocus = FocusNode(debugLabel: 'View all skills');
  final _headingFocus = FocusNode(debugLabel: 'About heading');
  late Future<AboutProfile> _profile;
  Future<void>? _panelDone;
  int _request = 0;

  /// True once the natural mobile column is known to fit the screen, letting
  /// the honeycomb absorb the middle and the skill line sit just above the
  /// bottom safe area without forcing extra section height.
  bool _mobileFits = false;
  double _mobileScale = 1.0;

  @override
  void initState() {
    super.initState();
    _profile = _load();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeMetrics() {
    // Resizes and rotations re-run the fit decision on the next frame.
    if (mounted) setState(() => _mobileFits = false);
  }

  void _measureMobileFit() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final box = _mobileContentKey.currentContext?.findRenderObject();
      if (box is! RenderBox || !box.hasSize) return;
      final height = MediaQuery.sizeOf(context).height;
      final safeBottom = MediaQuery.paddingOf(context).bottom;
      // Natural section height: content plus the fixed 48px top and
      // 24px + safe-area bottom padding.
      final natural = box.size.height + 72 + safeBottom;
      final fits = natural <= height - 1;
      final scale =
          fits ? (1 + (height - natural) / 600).clamp(1.0, 1.15) : 1.0;
      if (fits != _mobileFits ||
          (fits && (scale - _mobileScale).abs() > .001)) {
        setState(() {
          _mobileFits = fits;
          _mobileScale = scale;
        });
      }
    });
  }

  Future<AboutProfile> _load() async {
    final cached = widget.cachedContent?['about'];
    return AboutProfile.fromJson(cached is Map<String, dynamic>
        ? cached
        : await PortfolioApi.fetchAbout());
  }

  Rect? _sourceRect() {
    final box = _terminalSlot.currentContext?.findRenderObject() as RenderBox?;
    return box == null || !box.attached || !box.hasSize
        ? null
        : box.localToGlobal(Offset.zero) & box.size;
  }

  Future<void> _open(
      AboutPanelKind kind, AboutProfile profile, FocusNode trigger) async {
    final request = ++_request;
    if (_panel.active != null) {
      _panel.close();
      await _panelDone;
      if (!mounted || request != _request) return;
    }
    _panel.begin(kind, accessible: MediaQuery.of(context).accessibleNavigation);
    widget.onPanelVisibilityChanged?.call(true);
    void Function()? unlock;
    final biographyScroll =
        kind == AboutPanelKind.biography ? ScrollController() : null;
    try {
      unlock = lockAboutDocumentScroll();
      await WidgetsBinding.instance.endOfFrame;
      if (!mounted) return;
      final scroll = biographyScroll ?? _terminalScroll;
      final mobilePanel = MediaQuery.sizeOf(context).width < 600;
      final content = kind == AboutPanelKind.terminal
          ? (mobilePanel
              // Mobile expands into the layered card stack; desktop keeps the
              // terminal inventory.
              ? SkillsCardStack(
                  categories: profile.skillCategories,
                  controller: scroll,
                  onSweepComplete: _panel.reachedEnd,
                )
              : SkillsInventory(
                  categories: profile.skillCategories, controller: scroll))
          // The reading area scrolls without a visible scrollbar at any
          // screen size.
          : _biographyScrollable(scroll, profile);
      _panelDone = showAboutPanel(
          context: context,
          controller: _panel,
          scroll: scroll,
          content: content,
          prefersReducedMotion: () => _motionPreference.value,
          sourceRect: kind == AboutPanelKind.terminal ? _sourceRect : null);
      await _panelDone;
    } finally {
      unlock?.call();
      biographyScroll?.dispose();
      if (mounted) {
        final delta = _panel.handoffDelta;
        _panel.finish();
        widget.onPanelVisibilityChanged?.call(false);
        await WidgetsBinding.instance.endOfFrame;
        if (mounted) {
          if (delta.abs() > .5) {
            widget.onPageScrollHandoff?.call(delta);
          } else {
            (trigger.context != null ? trigger : _headingFocus).requestFocus();
          }
        }
      }
    }
  }

  /// The biography reading area: selectable paragraphs over the blurred page,
  /// with no visible scrollbar of its own on mobile.
  Widget _biographyScrollable(ScrollController scroll, AboutProfile profile) {
    return SingleChildScrollView(
        controller: scroll,
        padding: const EdgeInsets.all(24),
        child: SelectionArea(
            onSelectionChanged: (_) => _panel.interact(),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              // Biography content always sits over the dark scrim,
              // so it uses the fixed dark-surface text tokens.
              for (final paragraph in profile.aboutMe)
                Padding(
                    padding: const EdgeInsets.only(bottom: 20),
                    child: Text(paragraph,
                        style: AppTheme.of(context).body.copyWith(
                            fontSize: 17,
                            height: 1.75,
                            color: ProjectDeckStyle.text))),
              Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                      onPressed: _panel.close,
                      style: TextButton.styleFrom(
                          foregroundColor: AppColors.button),
                      child: const Text('Read less'))),
            ])));
  }

  @override
  void dispose() {
    _request++;
    _panel.dispose();
    WidgetsBinding.instance.removeObserver(this);
    _motionPreference.dispose();
    _terminalScroll.dispose();
    _biographyFocus.dispose();
    _terminalFocus.dispose();
    _allSkillsFocus.dispose();
    _headingFocus.dispose();
    super.dispose();
  }

  Widget _story(AboutProfile profile, bool mobile, {required int lineLimit}) {
    final t = AppTheme.of(context);
    final technologies = aboutTechnologies(profile.skillCategories);
    final core = technologies
        .where((technology) => technology.logoAsset != null)
        .toList()
      ..sort((a, b) {
        final ai = aboutCoreNames.indexOf(a.canonicalName);
        final bi = aboutCoreNames.indexOf(b.canonicalName);
        if (ai >= 0 || bi >= 0) {
          return (ai < 0 ? aboutCoreNames.length : ai)
              .compareTo(bi < 0 ? aboutCoreNames.length : bi);
        }
        return 0;
      });
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Focus(
          focusNode: _headingFocus,
          child: Semantics(
              header: true,
              child: Text('A Little About Me',
                  style: t.heading.copyWith(
                      color: aboutAccent(t), fontSize: mobile ? 28 : null)))),
      const SizedBox(height: 14),
      Text(
          profile.aboutMe.isEmpty
              ? 'Engineering practical systems from development to deployment.'
              : profile.aboutMe.first,
          maxLines: lineLimit,
          overflow: TextOverflow.ellipsis,
          style: t.body.copyWith(fontSize: mobile ? 15 : 17)),
      Align(
          alignment: Alignment.centerLeft,
          child: TextButton(
            style: TextButton.styleFrom(foregroundColor: aboutAccent(t)),
            focusNode: _biographyFocus,
            onPressed: () =>
                _open(AboutPanelKind.biography, profile, _biographyFocus),
            child: const Text('Read more ↗'),
          )),
      if (!mobile) ...[
        const SizedBox(height: 28),
        Text('Core stack', style: t.subheading),
        const SizedBox(height: 18),
        CoreStackIcons(technologies: core),
      ],
    ]);
  }

  Widget _terminal(AboutProfile profile) {
    final t = AppTheme.of(context);
    return SizedBox(
      key: _terminalSlot,
      height: (MediaQuery.sizeOf(context).height - 200).clamp(420.0, 720.0),
      child: _panel.active == AboutPanelKind.terminal
          ? DecoratedBox(
              decoration: BoxDecoration(
                  color: t.card,
                  border: Border.all(color: t.border),
                  borderRadius: BorderRadius.circular(16)),
              child: Center(
                  child: Text('Skills inventory is open', style: aboutMono(t))))
          : SkillsTerminal(
              categories: profile.skillCategories,
              controller: _terminalScroll,
              expandFocus: _terminalFocus,
              onExpand: () =>
                  _open(AboutPanelKind.terminal, profile, _terminalFocus)),
    );
  }

  /// Mobile layout: the introduction stays near the top, the honeycomb takes
  /// the flexible middle, and the skill line sits about 24px above the
  /// bottom safe area when the content fits the screen. Shorter screens keep
  /// the natural height and simply scroll — no forced section height.
  Widget _mobileLayout(AboutProfile profile) {
    final technologies = aboutTechnologies(profile.skillCategories);
    // Every technology with an available logo joins the honeycomb; core
    // stack names lead, the rest follow in profile order.
    final logoTechnologies =
        technologies.where((tech) => tech.logoAsset != null).toList()
          ..sort((a, b) {
            final ai = aboutCoreNames.indexOf(a.canonicalName);
            final bi = aboutCoreNames.indexOf(b.canonicalName);
            if (ai >= 0 || bi >= 0) {
              return (ai < 0 ? aboutCoreNames.length : ai)
                  .compareTo(bi < 0 ? aboutCoreNames.length : bi);
            }
            return 0;
          });
    final safeBottom = MediaQuery.paddingOf(context).bottom;
    Widget summaryLine() => SkillsSummaryLine(
          technologies: technologies,
          focusNode: _allSkillsFocus,
          onOpen: () =>
              _open(AboutPanelKind.terminal, profile, _allSkillsFocus),
        );
    if (!_mobileFits) {
      // First pass: render at natural size and measure after the frame.
      _measureMobileFit();
      return Padding(
        padding: EdgeInsets.fromLTRB(16, 48, 16, 24 + safeBottom),
        child: KeyedSubtree(
          key: _mobileContentKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _story(profile, true, lineLimit: 3),
              const SizedBox(height: 16),
              CoreStackHoneycomb(technologies: logoTechnologies),
              const SizedBox(height: 18),
              summaryLine(),
            ],
          ),
        ),
      );
    }
    // Fits: the honeycomb absorbs the surplus in the flexible middle and
    // grows slightly with it.
    return SizedBox(
      height: MediaQuery.sizeOf(context).height,
      child: Padding(
        padding: EdgeInsets.fromLTRB(16, 48, 16, 24 + safeBottom),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _story(profile, true, lineLimit: 3),
            Expanded(
              child: Center(
                child: CoreStackHoneycomb(
                    technologies: logoTechnologies, scale: _mobileScale),
              ),
            ),
            summaryLine(),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<bool>(
        valueListenable: _motionPreference,
        builder: (context, reduced, _) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
              disableAnimations:
                  MediaQuery.disableAnimationsOf(context) || reduced),
          child: Builder(builder: _buildContent),
        ),
      );

  Widget _buildContent(BuildContext context) => FutureBuilder<AboutProfile>(
        future: _profile,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return SectionLoadError(
                message: 'Unable to load profile details right now.',
                onRetry: () => setState(() => _profile = _load()));
          }
          if (!snapshot.hasData) {
            return const AboutSectionSkeleton();
          }
          final profile = snapshot.data!;
          return ListenableBuilder(
              listenable: _panel,
              builder: (context, _) {
                final size = MediaQuery.sizeOf(context);
                if (size.width < 600) return _mobileLayout(profile);
                // Tablet and desktop keep the terminal stance, with the
                // section following its content: no viewport-tall stretch and
                // no blank band before the Work section.
                return Padding(
                    padding: const EdgeInsets.fromLTRB(32, 112, 32, 48),
                    child: LayoutBuilder(builder: (context, constraints) {
                      if (constraints.maxWidth >= 960) {
                        return Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                  flex: 5,
                                  child: _story(profile, false, lineLimit: 5)),
                              const SizedBox(width: 40),
                              Expanded(flex: 7, child: _terminal(profile)),
                            ]);
                      }
                      return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _story(profile, false, lineLimit: 4),
                            const SizedBox(height: 28),
                            _terminal(profile),
                          ]);
                    }));
              });
        },
      );
}
