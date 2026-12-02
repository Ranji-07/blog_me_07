import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:portfolio/core/app_theme.dart';
import 'package:portfolio/core/responsive.dart';

class ContactIconButton extends StatefulWidget {
  final String semanticLabel;
  final String tooltip;
  final IconData? icon;
  final FaIconData? faIcon;
  final Future<void> Function() onPrimaryTap;
  final Future<void> Function() onSecondaryTap;
  final Future<void> Function()? onLongPress;
  final bool showBackground;
  final bool enabled;
  final String? actionLabel;
  final bool compact;

  const ContactIconButton({
    super.key,
    required this.semanticLabel,
    required this.tooltip,
    required this.onPrimaryTap,
    required this.onSecondaryTap,
    this.onLongPress,
    this.icon,
    this.faIcon,
    this.showBackground = true,
    this.enabled = true,
    this.actionLabel,
    this.compact = false,
  });

  @override
  State<ContactIconButton> createState() => _ContactIconButtonState();
}

class _ContactIconButtonState extends State<ContactIconButton> {
  bool _hovered = false;
  bool _focused = false;
  bool _busy = false;
  bool _pressed = false;

  Future<void> _runAction(Future<void> Function() action) async {
    if (_busy || !widget.enabled) {
      return;
    }
    setState(() => _busy = true);
    final stopwatch = Stopwatch()..start();
    try {
      await action();
    } finally {
      final remaining = 900 - stopwatch.elapsedMilliseconds;
      if (remaining > 0) {
        await Future<void>.delayed(Duration(milliseconds: remaining));
      }
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppTheme.of(context);
    final mobile = Responsive.isMobile(context);
    // A real touch device does not emit pointer-hover events, so it remains
    // stationary there. Keeping this enabled also makes the interaction work
    // when a mobile layout is viewed with a mouse (for example DevTools).
    final liftOnHover = _hovered;
    final iconColor = !widget.enabled
        ? t.text.withValues(alpha: 0.35)
        : (_hovered && !widget.showBackground ? t.button : t.text);

    return Tooltip(
      message: widget.tooltip,
      excludeFromSemantics: true,
      triggerMode: TooltipTriggerMode.manual,
      waitDuration: const Duration(milliseconds: 250),
      showDuration: const Duration(seconds: 3),
      child: Semantics(
        button: true,
        label: widget.semanticLabel,
        enabled: widget.enabled,
        child: FocusableActionDetector(
          enabled: widget.enabled,
          onShowFocusHighlight: (value) => setState(() => _focused = value),
          mouseCursor: widget.enabled
              ? SystemMouseCursors.click
              : SystemMouseCursors.basic,
          shortcuts: const <ShortcutActivator, Intent>{
            SingleActivator(LogicalKeyboardKey.enter): ActivateIntent(),
            SingleActivator(LogicalKeyboardKey.space): ActivateIntent(),
          },
          actions: <Type, Action<Intent>>{
            ActivateIntent: CallbackAction<ActivateIntent>(
              onInvoke: (_) {
                _runAction(widget.onPrimaryTap);
                return null;
              },
            ),
          },
          child: MouseRegion(
            onEnter: (_) => setState(() => _hovered = true),
            onExit: (_) => setState(() => _hovered = false),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap:
                  widget.enabled ? () => _runAction(widget.onPrimaryTap) : null,
              onSecondaryTap: widget.enabled
                  ? () => _runAction(widget.onSecondaryTap)
                  : null,
              onLongPress: widget.enabled && widget.onLongPress != null
                  ? () => _runAction(widget.onLongPress!)
                  : null,
              onTapDown: mobile && widget.enabled
                  ? (_) => setState(() => _pressed = true)
                  : null,
              onTapUp: mobile && widget.enabled
                  ? (_) => setState(() => _pressed = false)
                  : null,
              onTapCancel: mobile && widget.enabled
                  ? () => setState(() => _pressed = false)
                  : null,
              child: AnimatedSlide(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOutCubic,
                offset: liftOnHover ? const Offset(0, -.065) : Offset.zero,
                child: AnimatedOpacity(
                  duration: const Duration(milliseconds: 120),
                  opacity: _pressed ? .72 : 1,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 160),
                    curve: Curves.easeOut,
                    width: widget.actionLabel == null
                        ? (widget.compact ? 44 : 56)
                        : 132,
                    height: widget.actionLabel == null
                        ? (widget.compact ? 44 : 56)
                        : 48,
                    decoration: BoxDecoration(
                      color: widget.showBackground
                          ? (_hovered
                              ? t.buttonSoft
                              : t.surface.withValues(alpha: 0.32))
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(AppRadius.full),
                      border: _focused
                          ? Border.all(color: t.button, width: 1.6)
                          : (widget.showBackground
                              ? Border.all(
                                  color: _hovered ? t.button : t.border,
                                )
                              : null),
                      boxShadow: null,
                    ),
                    child: Center(
                      child: _busy
                          ? SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: iconColor,
                              ),
                            )
                          : widget.actionLabel != null
                              ? Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    if (widget.faIcon != null)
                                      FaIcon(widget.faIcon,
                                          color: iconColor, size: 18)
                                    else
                                      Icon(widget.icon,
                                          color: iconColor, size: 18),
                                    const SizedBox(width: AppSpacing.sm),
                                    Text(widget.actionLabel!,
                                        semanticsLabel: '',
                                        style:
                                            t.label.copyWith(color: iconColor)),
                                  ],
                                )
                              : widget.faIcon != null
                                  ? FaIcon(
                                      widget.faIcon,
                                      color: iconColor,
                                      size: 22,
                                    )
                                  : Icon(
                                      widget.icon,
                                      color: iconColor,
                                      size: 22,
                                    ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
