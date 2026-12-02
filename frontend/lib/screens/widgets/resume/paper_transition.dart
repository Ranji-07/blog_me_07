import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'paper_motion.dart';

/// Plays a paper clip behind the real resume panel. The dialog owns exit
/// timing; this widget only coordinates the pictures and panel visibility.
class PaperTransition extends StatefulWidget {
  final ValueNotifier<PaperMotionKind> motion;
  final bool reduced;
  final Widget child;

  const PaperTransition({
    super.key,
    required this.motion,
    required this.reduced,
    required this.child,
  });

  @override
  State<PaperTransition> createState() => _PaperTransitionState();
}

class _PaperTransitionState extends State<PaperTransition> {
  static final _played = <PaperMotionKind>{};

  Timer? _panelTimer;
  Timer? _clipTimer;
  PaperMotionKind _clip = PaperMotionKind.none;
  bool _panelVisible = true;
  int _run = 0;

  @override
  void initState() {
    super.initState();
    widget.motion.addListener(_motionChanged);
    if (!widget.reduced) _start(widget.motion.value);
  }

  @override
  void didUpdateWidget(covariant PaperTransition oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.motion != widget.motion) {
      oldWidget.motion.removeListener(_motionChanged);
      widget.motion.addListener(_motionChanged);
    }
    if (widget.reduced && !oldWidget.reduced) {
      _cancelTimers();
      _clip = PaperMotionKind.none;
      _panelVisible = true;
    }
  }

  void _motionChanged() => _start(widget.motion.value);

  void _cancelTimers() {
    _panelTimer?.cancel();
    _clipTimer?.cancel();
  }

  Future<void> _start(PaperMotionKind kind) async {
    _cancelTimers();
    if (!mounted) return;
    if (widget.reduced || kind == PaperMotionKind.none) {
      setState(() {
        _clip = PaperMotionKind.none;
        _panelVisible = true;
      });
      return;
    }

    // Animated images otherwise resume from their previous frame on replay.
    if (_played.contains(kind)) await PaperMotion.image(kind).evict();
    _played.add(kind);
    if (!mounted) return;
    setState(() {
      _clip = kind;
      _panelVisible = false;
      _run++;
    });

    if (kind == PaperMotionKind.open) {
      final length = PaperMotion.length(kind);
      _panelTimer = Timer(length * .86, () {
        if (mounted && _clip == kind) setState(() => _panelVisible = true);
      });
      _clipTimer = Timer(length - const Duration(milliseconds: 60), () {
        if (mounted && _clip == kind) {
          setState(() => _clip = PaperMotionKind.none);
        }
      });
    }
  }

  @override
  void dispose() {
    _cancelTimers();
    widget.motion.removeListener(_motionChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.reduced) return widget.child;
    final screen = MediaQuery.sizeOf(context);
    final dialogWidth = screen.width < 760 ? screen.width - 32 : 760.0;
    final panelWidth = screen.width < 760 ? dialogWidth - 16 : 560.0;
    final panelHeight =
        math.min(panelWidth * 1.414, screen.height * .72);
    final videoHeight = panelHeight / PaperMotion.pageHeight;
    final videoWidth = videoHeight * PaperMotion.videoAspect;
    final left = screen.width / 2 -
        (PaperMotion.pageLeft + PaperMotion.pageWidth / 2) * videoWidth;
    final top = screen.height / 2 -
        (PaperMotion.pageTop + PaperMotion.pageHeight / 2) * videoHeight;

    return Stack(
      fit: StackFit.expand,
      children: [
        if (_clip != PaperMotionKind.none)
          Positioned(
            left: left,
            top: top,
            width: videoWidth,
            height: videoHeight,
            child: IgnorePointer(
              child: Image(
                key: ValueKey('${_clip.name}#$_run'),
                image: PaperMotion.image(_clip),
                fit: BoxFit.fill,
                gaplessPlayback: true,
                filterQuality: FilterQuality.medium,
                excludeFromSemantics: true,
                errorBuilder: (_, __, ___) => const SizedBox.shrink(),
              ),
            ),
          ),
        Center(
          child: IgnorePointer(
            ignoring: !_panelVisible,
            child: ExcludeSemantics(
              excluding: !_panelVisible,
              child: AnimatedOpacity(
                opacity: _panelVisible ? 1 : 0,
                duration: Duration(milliseconds: _panelVisible ? 140 : 90),
                child: widget.child,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
