import 'dart:async';

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/material.dart';
import 'package:portfolio/common/widgets/section_load_error.dart';
import 'package:portfolio/core/app_theme.dart';
import 'package:portfolio/screens/widgets/landing/landing_content.dart';
import 'package:portfolio/screens/widgets/landing/landing_layout.dart';
import 'package:portfolio/screens/widgets/landing/landing_skeleton.dart';
import 'package:portfolio/services/about_motion_preference.dart';
import 'package:portfolio/services/portfolio_api.dart';

class LandingScreen extends StatefulWidget {
  final VoidCallback onEnter;
  final VoidCallback onProjects;
  final ValueChanged<Map<String, dynamic>> onPortfolioContentLoaded;
  final ValueListenable<double> scrollProgress;

  const LandingScreen({
    super.key,
    required this.onEnter,
    required this.onProjects,
    required this.onPortfolioContentLoaded,
    required this.scrollProgress,
  });

  @override
  State<LandingScreen> createState() => _LandingScreenState();
}

class _LandingScreenState extends State<LandingScreen> {
  static bool _hasPlayedIntroThisSession = false;
  final _motion = createAboutMotionPreference();
  LandingContent? _content;
  String? _error;
  Timer? _typewriterTimer;
  int _roleIndex = 0;
  int _visibleCharacters = 0;
  bool _isDeleting = false;
  bool _animateIntro = false;

  bool get _reduced => _motion.value || MediaQuery.disableAnimationsOf(context);

  @override
  void initState() {
    super.initState();
    _motion.addListener(_motionChanged);
    _loadContent();
  }

  @override
  void dispose() {
    _typewriterTimer?.cancel();
    _motion.removeListener(_motionChanged);
    _motion.dispose();
    super.dispose();
  }

  void _motionChanged() {
    if (!mounted) return;
    if (_motion.value) _freezeTypewriter();
    setState(() {});
  }

  /// Reduced motion must land on a complete role, never mid-word.
  void _freezeTypewriter() {
    _typewriterTimer?.cancel();
    final roles = _content?.displayRoles ?? const <String>[];
    if (roles.isEmpty) return;
    _roleIndex = _roleIndex.clamp(0, roles.length - 1);
    _visibleCharacters = roles[_roleIndex].length;
  }

  Future<void> _loadContent() async {
    try {
      final decoded = await PortfolioApi.fetchAll();
      if (!mounted) {
        return;
      }
      widget.onPortfolioContentLoaded(decoded);
      final reduced = _reduced;
      _animateIntro = !reduced && !_hasPlayedIntroThisSession;
      _hasPlayedIntroThisSession = true;
      final content = LandingContent.fromJson(decoded);
      if (reduced) {
        // Present the first role complete, without typing or cycling.
        _roleIndex = 0;
        final roles = content.displayRoles;
        _visibleCharacters = roles.isEmpty ? 0 : roles.first.length;
      }
      setState(() => _content = content);
      if (!reduced) _startTypewriter(withIntroDelay: _animateIntro);
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Unable to load portfolio details.');
      }
    }
  }

  void _startTypewriter({required bool withIntroDelay}) {
    _typewriterTimer?.cancel();
    final roles = _content?.displayRoles ?? const <String>[];
    if (roles.isEmpty) {
      return;
    }
    _roleIndex = 0;
    _visibleCharacters = 0;
    _isDeleting = false;
    if (withIntroDelay) {
      _typewriterTimer = Timer(
        const Duration(milliseconds: 780),
        _scheduleTypewriterTick,
      );
    } else {
      _scheduleTypewriterTick();
    }
  }

  void _scheduleTypewriterTick() {
    final roles = _content?.displayRoles ?? const <String>[];
    if (!mounted || roles.isEmpty) {
      return;
    }
    final role = roles[_roleIndex];
    Duration delay = const Duration(milliseconds: 72);

    if (!_isDeleting && _visibleCharacters < role.length) {
      _visibleCharacters++;
    } else if (!_isDeleting) {
      if (roles.length == 1) {
        return;
      }
      _isDeleting = true;
      delay = const Duration(milliseconds: 1250);
    } else if (_visibleCharacters > 0) {
      _visibleCharacters--;
      delay = const Duration(milliseconds: 42);
    } else {
      _roleIndex = (_roleIndex + 1) % roles.length;
      _isDeleting = false;
      delay = const Duration(milliseconds: 380);
    }

    setState(() {});
    _typewriterTimer = Timer(delay, _scheduleTypewriterTick);
  }

  void _explorePortfolio() {
    unawaited(_trackVisit());
    widget.onEnter();
  }

  Future<void> _trackVisit() async {
    try {
      await PortfolioApi.recordVisit();
    } catch (_) {
      // Analytics must never prevent navigation.
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppTheme.of(context);
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [t.background, t.surface, t.background],
        ),
      ),
      child: SafeArea(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: _error != null
              ? SectionLoadError(message: _error!, onRetry: _loadContent)
              : _content == null
                  ? const LandingSkeleton()
                  : LandingLayout(
                      content: _content!,
                      roleIndex: _roleIndex,
                      visibleCharacters: _visibleCharacters,
                      animateIntro: _animateIntro,
                      reducedMotion: _reduced,
                      scrollProgress: widget.scrollProgress,
                      onExplore: _explorePortfolio,
                      onProjects: widget.onProjects,
                    ),
        ),
      ),
    );
  }
}
