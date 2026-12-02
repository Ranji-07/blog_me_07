import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:portfolio/core/app_theme.dart';
import 'package:portfolio/models/journey_content.dart';

/// One node on the journey curve: an outlined circular icon for the entry's
/// kind (education, work, certification), the current role filled orange with
/// a soft pulsing glow, and a compact label alternating above and below the
/// curve. The whole cell is the target for taps, hover, and keyboard focus;
/// Enter and Space open the detail panel.
class TimelineNode extends StatefulWidget {
  final JourneyEvent entry;
  final double lineY;
  final bool labelAbove;
  final bool selected;

  /// Whether hovering this node can open the detail panel (desktop only).
  final bool hoverEnabled;

  /// Drives the soft pulsing glow of the current role. Null keeps the glow
  /// static (reduced motion).
  final Animation<double>? glow;

  final VoidCallback onTap;
  final FocusNode? focusNode;
  final VoidCallback? onFocused;
  final void Function(bool inside, PointerDeviceKind kind) onHover;

  const TimelineNode({
    super.key,
    required this.entry,
    required this.lineY,
    required this.labelAbove,
    required this.selected,
    this.hoverEnabled = false,
    this.glow,
    this.focusNode,
    this.onFocused,
    required this.onTap,
    required this.onHover,
  });

  @override
  State<TimelineNode> createState() => _TimelineNodeState();
}

class _TimelineNodeState extends State<TimelineNode> {
  bool _focused = false;

  IconData get _kindIcon => switch (widget.entry.kind) {
        'Education' => Icons.school_outlined,
        'Work' => Icons.work_outline,
        _ => Icons.workspace_premium_outlined,
      };

  @override
  Widget build(BuildContext context) {
    final t = AppTheme.of(context);
    final accent = t.button;
    final active = widget.selected || widget.entry.isCurrent;

    Widget circle() => Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: active ? accent : t.background,
            border:
                Border.all(color: active ? accent : t.textMuted, width: 1.5),
          ),
          child: Icon(
            _kindIcon,
            size: 17,
            color: active ? t.background : t.textMuted,
          ),
        );

    Widget node = circle();
    if (widget.entry.isCurrent) {
      final glow = widget.glow ?? const AlwaysStoppedAnimation<double>(.55);
      node = AnimatedBuilder(
        animation: glow,
        child: node,
        builder: (context, child) => DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: accent.withValues(alpha: .12 + .22 * glow.value),
                blurRadius: 16,
                spreadRadius: 2 + 6 * glow.value,
              ),
            ],
          ),
          child: child,
        ),
      );
    }
    if (_focused) {
      node = DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: accent, width: 2),
        ),
        child: Padding(padding: const EdgeInsets.all(2), child: node),
      );
    }

    final label = Column(mainAxisSize: MainAxisSize.min, children: [
      Text(widget.entry.shortDate,
          textAlign: TextAlign.center,
          style: t.label
              .copyWith(fontSize: 11, color: active ? accent : t.textMuted)),
      const SizedBox(height: 3),
      Text(widget.entry.label,
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: t.label.copyWith(fontSize: 11, color: t.text)),
      if (widget.entry.isCurrent)
        Text('PRESENT', style: t.label.copyWith(fontSize: 10, color: accent)),
    ]);

    return MergeSemantics(
      child: Semantics(
        button: true,
        selected: widget.selected,
        label: 'Show details for ${widget.entry.title}',
        child: FocusableActionDetector(
          focusNode: widget.focusNode,
          shortcuts: const {
            SingleActivator(LogicalKeyboardKey.enter): ActivateIntent(),
            SingleActivator(LogicalKeyboardKey.space): ActivateIntent(),
          },
          actions: {
            ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: (_) {
              widget.onTap();
              return null;
            })
          },
          onFocusChange: (hasFocus) {
            setState(() => _focused = hasFocus);
            if (hasFocus) widget.onFocused?.call();
          },
          child: MouseRegion(
            cursor: SystemMouseCursors.click,
            onEnter: (event) {
              if (widget.hoverEnabled) widget.onHover(true, event.kind);
            },
            onExit: (event) {
              if (widget.hoverEnabled) widget.onHover(false, event.kind);
            },
            child: GestureDetector(
              // Real pointer taps; its tap action merges into the labelled
              // semantics node, so assistive clicks activate it too.
              behavior: HitTestBehavior.opaque,
              onTap: widget.onTap,
              child: ExcludeSemantics(
                child: Stack(clipBehavior: Clip.none, children: [
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: widget.labelAbove ? 190 - widget.lineY + 27 : null,
                    top: widget.labelAbove ? null : widget.lineY + 27,
                    child: label,
                  ),
                  Positioned(
                    left: 51,
                    top: widget.lineY - 17,
                    width: 34,
                    height: 34,
                    child: Center(child: node),
                  ),
                ]),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
