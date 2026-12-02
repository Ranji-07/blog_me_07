import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:portfolio/core/app_theme.dart';
import 'package:portfolio/models/technology.dart';
import 'package:portfolio/services/about_motion_preference.dart';
import 'technology_icon.dart';

class CoreStackHoneycomb extends StatefulWidget {
  final List<Technology> technologies;

  /// Grows the whole field slightly on taller screens; 1.0 keeps the
  /// comfortable default pitch and icon sizes.
  final double scale;

  const CoreStackHoneycomb(
      {super.key, required this.technologies, this.scale = 1.0});

  @override
  State<CoreStackHoneycomb> createState() => _CoreStackHoneycombState();
}

class _CoreStackHoneycombState extends State<CoreStackHoneycomb> {
  Offset _pan = Offset.zero;
  bool _dragging = false;

  /// Axial (q, r) coordinates for a full hexagon of cells: the centre, then
  /// one ring at a time, so every technology with a logo keeps a slot no
  /// matter how many the profile lists.
  static List<Offset> _cellsFor(int count) {
    final cells = <Offset>[Offset.zero];
    for (var ring = 1; cells.length < count; ring++) {
      for (var q = -ring; q <= ring; q++) {
        for (var r = -ring; r <= ring; r++) {
          final distance = (q.abs() + r.abs() + (q + r).abs()) ~/ 2;
          if (distance == ring && cells.length < count) {
            cells.add(Offset(q.toDouble(), r.toDouble()));
          }
        }
      }
    }
    return cells;
  }

  @override
  Widget build(BuildContext context) {
    final t = AppTheme.of(context);
    final s = widget.scale;
    final cells = _cellsFor(widget.technologies.length);
    final count = cells.length;
    if (count == 0) return const SizedBox.shrink();
    // Wide fields (a third ring) tighten the pitch so every icon stays
    // inside the frame; one or two rings keep the roomier spacing.
    final pitch = (count > 19 ? 44.0 : 56.0) * s;
    final pitchY = (count > 19 ? 38.5 : 49.0) * s;
    final bubbleSize = 48.0 * s;
    Offset point(int index) {
      final cell = cells[index];
      return Offset(cell.dx * pitch + cell.dy * pitch / 2, cell.dy * pitchY);
    }

    var selected = 0;
    for (var i = 1; i < count; i++) {
      if ((point(i) + _pan).distance < (point(selected) + _pan).distance) {
        selected = i;
      }
    }
    final duration = _dragging || prefersReducedMotion(context)
        ? Duration.zero
        : const Duration(milliseconds: 250);
    return Focus(
      descendantsAreTraversable: false,
      onKeyEvent: (node, event) {
        if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
          return KeyEventResult.ignored;
        }
        final delta = switch (event.logicalKey) {
          LogicalKeyboardKey.arrowLeft || LogicalKeyboardKey.arrowUp => -1,
          LogicalKeyboardKey.arrowRight || LogicalKeyboardKey.arrowDown => 1,
          _ => 0,
        };
        if (delta == 0) return KeyEventResult.ignored;
        setState(() => _pan = -point((selected + delta) % count));
        return KeyEventResult.handled;
      },
      child: Semantics(
        label:
            'Core technology explorer. Use arrow keys or select a technology.',
        value: widget.technologies[selected].canonicalName,
        child: LayoutBuilder(builder: (context, constraints) {
          final center = Offset(constraints.maxWidth / 2, 154 * s);
          Widget bubble(int i) {
            final technology = widget.technologies[i];
            final relative = point(i) + _pan;
            final position = center + relative;
            return AnimatedPositioned(
              duration: duration,
              curve: Curves.easeOut,
              left: position.dx - bubbleSize / 2,
              top: position.dy - bubbleSize / 2,
              width: bubbleSize,
              height: bubbleSize,
              child: MergeSemantics(
                  child: Semantics(
                label: 'Select ${technology.canonicalName}',
                selected: selected == i,
                child: Tooltip(
                  message: technology.canonicalName,
                  excludeFromSemantics: true,
                  child: TextButton(
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      shape: const CircleBorder(),
                      // Bare symbols like the desktop icon rows: no tile or
                      // box behind the logos at any state; the selected one
                      // stands out through size and its brand colours.
                      backgroundColor: Colors.transparent,
                    ),
                    onPressed: () => setState(() {
                      _dragging = false;
                      _pan = -point(i);
                    }),
                    child: Center(
                      child: TechnologyIcon(
                          technology: technology,
                          size: (selected == i ? 36.0 : 30.0) * s,
                          selected: selected == i,
                          removeServiceBackground: true),
                    ),
                  ),
                ),
              )),
            );
          }

          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onPanStart: (_) => setState(() => _dragging = true),
            onPanUpdate: (event) => setState(() {
              _pan = Offset((_pan.dx + event.delta.dx).clamp(-140.0, 140.0),
                  (_pan.dy + event.delta.dy).clamp(-130.0, 130.0));
            }),
            onPanEnd: (_) => setState(() => _dragging = false),
            onPanCancel: () => setState(() => _dragging = false),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Builder(
                    builder: (context) => DecoratedBox(
                          position: DecorationPosition.foreground,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(AppRadius.sm),
                            border: Focus.of(context).hasPrimaryFocus
                                ? Border.all(color: aboutAccent(t), width: 2)
                                : null,
                          ),
                          child: SizedBox(
                              height: 328 * s,
                              child: ClipRect(
                                  child: Stack(children: [
                                for (var i = 0; i < count; i++)
                                  if (i != selected) bubble(i),
                                bubble(selected),
                              ]))),
                        )),
                // The selected name sits in its own clear line below the field
                // instead of on a chip overlapping the icons underneath.
                const SizedBox(height: 8),
                SizedBox(
                  height: 20,
                  child: ExcludeSemantics(
                    child: Center(
                      child: Text(
                        widget.technologies[selected].canonicalName,
                        style: aboutMono(t, size: 11, color: aboutAccent(t)),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}
