import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:portfolio/core/app_theme.dart';
import 'package:portfolio/core/responsive.dart';
import 'package:portfolio/models/journey_content.dart';
import 'package:portfolio/screens/widgets/journey/floating_detail_card.dart';
import 'package:portfolio/screens/widgets/journey/journey_layout.dart';
import 'package:portfolio/screens/widgets/journey/timeline_node.dart';
import 'package:portfolio/screens/widgets/journey/timeline_painter.dart';
import 'package:portfolio/services/about_motion_preference.dart';

/// Opens the journey sideways. The floating detail lives in the overlay so
/// opening even a long entry never changes the layout of the Work section.
///
/// Desktop opens on hover (with a short exit delay while the pointer crosses
/// between node and panel) and pins on click; touch opens on tap, closes on
/// an outside tap or the device back key, and Escape closes the card while
/// the page is the top route.
class JourneyTimeline extends StatefulWidget {
  final List<JourneyEvent> entries;
  const JourneyTimeline({super.key, required this.entries});

  @override
  State<JourneyTimeline> createState() => _JourneyTimelineState();
}

class _JourneyTimelineState extends State<JourneyTimeline>
    with TickerProviderStateMixin, ReducedMotionState {
  final _scroll = ScrollController();
  final _portal = OverlayPortalController();
  final _frame = GlobalKey();
  final _closeFocus = FocusNode(debugLabel: 'journey-card-close');
  final _entryFocus = <FocusNode>[];
  int _activeEntry = 0;
  ScrollPosition? _pageScroll;
  JourneyLayout? _target;
  int? _selected;
  int _lastSelected = 0;
  int _selectionRevision = 0;
  double _viewportWidth = 0;
  bool _pinned = false;
  bool _closing = false;
  DateTime? _hoverMutedUntil;
  late final AnimationController _pulse;
  ModalRoute<Object?>? _route;
  Timer? _hoverClose;
  Timer? _exitFade;

  @override
  void initState() {
    super.initState();
    _syncEntryFocus();
    _pulse = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1600));
    HardwareKeyboard.instance.addHandler(_handleKey);
  }

  // The only Escape path for the card. A global handler is used because a
  // hover-opened card may not hold focus, and the focus-based route Escape
  // never reaches the page route (its DismissIntent action is disabled).
  // While a dialog sits above the page it owns Escape, so the card stays.
  bool _handleKey(KeyEvent event) {
    if (event is! KeyDownEvent ||
        event.logicalKey != LogicalKeyboardKey.escape ||
        _selected == null ||
        !(_route?.isCurrent ?? true)) {
      return false;
    }
    _close();
    return true;
  }

  // The current role pulses softly. Nothing animates when no entry is
  // current, and reduced motion keeps the glow static.
  void _syncPulse() {
    final run = !reduceMotion && widget.entries.any((e) => e.isCurrent);
    if (!run) {
      if (_pulse.isAnimating) _pulse.stop();
    } else if (!_pulse.isAnimating) {
      _pulse.repeat(reverse: true);
    }
  }

  @override
  void didChangeReducedMotion() => _syncPulse();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _route = ModalRoute.of(context);
    _syncPulse();
    final position = Scrollable.maybeOf(context, axis: Axis.vertical)?.position;
    if (_pageScroll != position) {
      _pageScroll?.removeListener(_onPageScroll);
      _pageScroll = position?..addListener(_onPageScroll);
    }
  }

  void _onPageScroll() {
    if (_selected != null) _close();
  }

  @override
  void didUpdateWidget(covariant JourneyTimeline oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncEntryFocus();
    _syncPulse();
    if (_selected != null && _selected! >= widget.entries.length) _close();
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_handleKey);
    _pageScroll?.removeListener(_onPageScroll);
    _hoverClose?.cancel();
    _exitFade?.cancel();
    _pulse.dispose();
    _closeFocus.dispose();
    for (final node in _entryFocus) {
      node.dispose();
    }
    _scroll.dispose();
    super.dispose();
  }

  void _syncEntryFocus() {
    final count = widget.entries.length;
    while (_entryFocus.length > count) {
      _entryFocus.removeLast().dispose();
    }
    while (_entryFocus.length < count) {
      _entryFocus.add(FocusNode());
    }
    if (_activeEntry >= count) _activeEntry = 0;
    for (var i = 0; i < count; i++) {
      _entryFocus[i].skipTraversal = i != _activeEntry;
    }
  }

  KeyEventResult _moveEntryFocus(FocusNode node, KeyEvent event) {
    if (_entryFocus.isEmpty ||
        (event is! KeyDownEvent && event is! KeyRepeatEvent)) {
      return KeyEventResult.ignored;
    }
    final delta = switch (event.logicalKey) {
      LogicalKeyboardKey.arrowLeft => -1,
      LogicalKeyboardKey.arrowRight => 1,
      _ => 0,
    };
    if (delta == 0) return KeyEventResult.ignored;
    final next =
        _entryFocus[(_activeEntry + delta).clamp(0, _entryFocus.length - 1)];
    next.requestFocus();
    final target = next.context;
    if (target != null) {
      Scrollable.ensureVisible(target,
          alignmentPolicy: delta < 0
              ? ScrollPositionAlignmentPolicy.keepVisibleAtStart
              : ScrollPositionAlignmentPolicy.keepVisibleAtEnd);
    }
    return KeyEventResult.handled;
  }

  void _cancelHoverClose() => _hoverClose?.cancel();

  void _scheduleHoverClose() {
    if (_pinned || _selected == null) return;
    _hoverClose?.cancel();
    _hoverClose = Timer(const Duration(milliseconds: 240), () {
      if (mounted && _selected != null) _close();
    });
  }

  void _hoverNode(int index, bool inside, PointerDeviceKind kind) {
    if (!inside) {
      _scheduleHoverClose();
      return;
    }
    // Touch pointers can emit stray hover events; only a real mouse hovers.
    if (kind != PointerDeviceKind.mouse) return;
    // After a close, a pointer parked over the node would instantly re-open
    // the card the moment it is uncovered; give the close a moment to win.
    final muted = _hoverMutedUntil;
    if (muted != null && DateTime.now().isBefore(muted)) return;
    _cancelHoverClose();
    _select(index, fromHover: true);
  }

  void _close() {
    _selectionRevision++;
    _cancelHoverClose();
    if (_selected == null || !mounted) return;
    // Idempotent while a close is already fading out (an outside tap, page
    // scroll or back navigation can land during the fade); the running fade
    // must survive the duplicate call.
    if (_closing) return;
    _exitFade?.cancel();
    // See _hoverNode: swallow the phantom re-entry that follows the fade.
    _hoverMutedUntil = DateTime.now().add(const Duration(milliseconds: 600));
    if (reduceMotion) {
      _portal.hide();
      setState(() {
        _selected = null;
        _pinned = false;
        _closing = false;
      });
      return;
    }
    // Animate out (fade + settle), then drop the overlay entirely.
    setState(() => _closing = true);
    _exitFade = Timer(const Duration(milliseconds: 190), () {
      if (!mounted) return;
      _portal.hide();
      setState(() {
        _selected = null;
        _pinned = false;
        _closing = false;
      });
    });
  }

  void _select(int index, {required bool fromHover}) {
    _cancelHoverClose();
    _exitFade?.cancel();
    if (!_closing && _selected == index) {
      if (fromHover) return;
      if (!_pinned) {
        // A click on a hover-opened node pins the panel in place. The hover
        // that opened it may still be mid-animation with the portal hidden,
        // so a pin always ends with the card visible.
        setState(() => _pinned = true);
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && _selected != null && !_closing) _portal.show();
        });
        return;
      }
      _close();
      return;
    }
    final revision = ++_selectionRevision;
    _portal.hide();
    setState(() {
      _selected = index;
      _lastSelected = index;
      _pinned = !fromHover;
      _closing = false;
      _hoverMutedUntil = null;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted || revision != _selectionRevision || !_scroll.hasClients) {
        return;
      }
      final target = _target!;
      final offset = (target.cardCenter - _viewportWidth / 2)
          .clamp(0.0, math.max(0.0, target.width - _viewportWidth))
          .toDouble();
      await _scroll.animateTo(offset,
          duration:
              reduceMotion ? Duration.zero : const Duration(milliseconds: 360),
          curve: Curves.easeInOutCubic);
      if (mounted && revision == _selectionRevision) {
        _portal.show();
        // Land focus on the close button once the panel exists, so keyboard
        // users start inside the panel.
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && _selected != null) {
            _closeFocus.requestFocus();
          }
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (widget.entries.isEmpty) return const SizedBox.shrink();
    final t = AppTheme.of(context);
    final mobile = Responsive.isMobile(context);
    final reduceMotion = this.reduceMotion;
    final cardWidth = math.min(320.0, MediaQuery.sizeOf(context).width - 24);
    final duration =
        reduceMotion ? Duration.zero : const Duration(milliseconds: 360);
    return PopScope(
      canPop: _selected == null,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _close();
      },
      child: OverlayPortal(
        controller: _portal,
        overlayChildBuilder: (_) => _overlayCard(cardWidth),
        child: LayoutBuilder(builder: (context, constraints) {
          _viewportWidth = constraints.maxWidth;
          final count = widget.entries.length;
          final width = math.max(constraints.maxWidth, count * 148.0);
          final closed = JourneyLayout.closed(width, count, _lastSelected);
          _target = _selected == null
              ? closed
              : JourneyLayout.open(width, count, _selected!, cardWidth);
          final scrollable = width > constraints.maxWidth;
          return SizedBox(
            key: _frame,
            // Desktop and tablet show a scrollbar; the extra band keeps its
            // thumb below the lower labels instead of across them.
            height: mobile ? 190 : (scrollable ? 198 : 190),
            child: NotificationListener<ScrollStartNotification>(
              onNotification: (notification) {
                if (notification.dragDetails != null) _close();
                return false;
              },
              child: Scrollbar(
                controller: _scroll,
                // Mobile keeps the curved strip clean: swipe alone navigates.
                thumbVisibility: !mobile && scrollable,
                child: _edgeFades(
                  scrollable: scrollable,
                  child: SingleChildScrollView(
                    controller: _scroll,
                    scrollDirection: Axis.horizontal,
                    child: TweenAnimationBuilder<JourneyLayout>(
                      tween: JourneyLayoutTween(begin: closed, end: _target!),
                      duration: duration,
                      curve: Curves.easeInOutCubic,
                      builder: (context, layout, _) => SizedBox(
                        width: layout.width,
                        height: 190,
                        child: Focus(
                          canRequestFocus: false,
                          onKeyEvent: _moveEntryFocus,
                          child: Stack(children: [
                            Positioned.fill(
                              child: GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                excludeFromSemantics: true,
                                onTap: _close,
                                child: CustomPaint(
                                  painter: TimelinePainter(
                                    layout: layout,
                                    // White at 18% per the journey design; the
                                    // light theme falls back to a dark tone.
                                    lineColor: t.isDark
                                        ? Colors.white.withValues(alpha: .18)
                                        : const Color(0xFF181512)
                                            .withValues(alpha: .12),
                                    accent: t.button,
                                    selected: _selected ?? _lastSelected,
                                  ),
                                ),
                              ),
                            ),
                            for (var i = 0; i < count; i++)
                              Positioned(
                                left: layout.centers[i] - 68,
                                top: 0,
                                width: 136,
                                height: 190,
                                child: TimelineNode(
                                  focusNode: _entryFocus[i],
                                  onFocused: () {
                                    if (i == _activeEntry) return;
                                    _entryFocus[_activeEntry].skipTraversal =
                                        true;
                                    _activeEntry = i;
                                    _entryFocus[i].skipTraversal = false;
                                  },
                                  entry: widget.entries[i],
                                  lineY: journeyNodeY(i, count),
                                  labelAbove:
                                      i.isEven && !widget.entries[i].isCurrent,
                                  selected: _selected == i,
                                  hoverEnabled: !mobile,
                                  glow: reduceMotion ? null : _pulse,
                                  onTap: () => _select(i, fromHover: false),
                                  onHover: (inside, kind) =>
                                      _hoverNode(i, inside, kind),
                                ),
                              ),
                          ]),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  /// Fades whichever strip edge has more journey beyond it, so the cut-off
  /// node reads as "scroll for more" on touch screens without a scrollbar.
  Widget _edgeFades({required bool scrollable, required Widget child}) {
    if (!scrollable) return child;
    return AnimatedBuilder(
      animation: _scroll,
      child: child,
      builder: (context, child) {
        final hasClients = _scroll.hasClients;
        final offset = hasClients ? _scroll.offset : 0.0;
        final max = hasClients && _scroll.position.hasContentDimensions
            ? _scroll.position.maxScrollExtent
            : double.infinity;
        final fadeLeft = offset > 4;
        final fadeRight = offset < max - 4;
        return ShaderMask(
          blendMode: BlendMode.dstIn,
          shaderCallback: (bounds) {
            final edge = math.min(40.0, bounds.width / 6) / bounds.width;
            return LinearGradient(
              colors: [
                fadeLeft ? Colors.transparent : Colors.white,
                Colors.white,
                Colors.white,
                fadeRight ? Colors.transparent : Colors.white,
              ],
              stops: [0, edge, 1 - edge, 1],
            ).createShader(bounds);
          },
          child: child,
        );
      },
    );
  }

  Widget _overlayCard(double cardWidth) {
    if (_selected == null || _selected! >= widget.entries.length) {
      return const SizedBox.shrink();
    }
    final size = MediaQuery.sizeOf(context);
    final reduceMotion = this.reduceMotion;
    final safeTop =
        math.min(MediaQuery.paddingOf(context).top + 88, size.height * .2);
    final height = math.min(300.0, math.max(80.0, size.height - safeTop - 24));
    return AnimatedBuilder(
      animation: _scroll,
      builder: (context, _) {
        final box = _frame.currentContext?.findRenderObject() as RenderBox?;
        if (box == null) return const SizedBox.shrink();
        final point = box.localToGlobal(Offset.zero) +
            Offset(
              _target!.cardCenter - _scroll.offset,
              journeyNodeY(_selected!, widget.entries.length),
            );
        final centerX =
            point.dx.clamp(12 + cardWidth / 2, size.width - 12 - cardWidth / 2);
        final centerY =
            point.dy.clamp(safeTop + height / 2, size.height - 20 - height / 2);
        final positioned = Positioned(
          left: centerX - cardWidth / 2,
          top: centerY - height / 2,
          child: SizedBox(
            width: cardWidth,
            height: height,
            child: MouseRegion(
              onEnter: (_) => _cancelHoverClose(),
              onExit: (_) => _scheduleHoverClose(),
              child: TweenAnimationBuilder<double>(
                tween: Tween(
                    begin: _closing ? 1.0 : 0.0, end: _closing ? 0.0 : 1.0),
                duration: reduceMotion
                    ? Duration.zero
                    : const Duration(milliseconds: 180),
                curve: Curves.easeOut,
                builder: (context, value, child) => Opacity(
                  opacity: value,
                  child: Transform.translate(
                    offset: Offset(0, 8 * (1 - value)),
                    child: child,
                  ),
                ),
                child: FloatingDetailCard(
                  key: ValueKey(widget.entries[_selected!].sortDate),
                  entry: widget.entries[_selected!],
                  onClose: _close,
                  closeFocusNode: _closeFocus,
                ),
              ),
            ),
          ),
        );
        // A pinned panel (opened by tap or click) makes an outside tap the
        // close affordance; hover-opened panels keep the page interactive.
        if (!_pinned) return positioned;
        return SizedBox.expand(
          child: Stack(children: [
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                excludeFromSemantics: true,
                onTap: _close,
                child: const SizedBox.expand(),
              ),
            ),
            positioned,
          ]),
        );
      },
    );
  }
}
