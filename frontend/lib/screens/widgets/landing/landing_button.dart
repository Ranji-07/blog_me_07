import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:portfolio/core/app_theme.dart';

class LandingButton extends StatefulWidget {
  final String label;
  final IconData? icon;
  final bool outlined;
  final bool compact;
  final FutureOr<void> Function() onPressed;

  const LandingButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.outlined = false,
    this.compact = false,
  });

  @override
  State<LandingButton> createState() => _LandingButtonState();
}

class _LandingButtonState extends State<LandingButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final t = AppTheme.of(context);
    final buttonHeight = widget.compact ? 44.0 : 48.0;
    final buttonWidth = widget.compact ? 0.0 : 176.0;
    void onPressed() {
      Future.sync(widget.onPressed);
    }

    final button = widget.outlined
        ? OutlinedButton.icon(
            onPressed: onPressed,
            icon: widget.icon == null
                ? const SizedBox.shrink()
                : AnimatedSlide(
                    duration: const Duration(milliseconds: 180),
                    offset: _hovered ? const Offset(0.16, 0) : Offset.zero,
                    child: Icon(widget.icon, size: 19),
                  ),
            label: Text(
              widget.label,
              // Buttons keep the sans body face; mono is reserved for labels
              // so the compact CTAs still fit at 360px widths.
              style: t.label.copyWith(
                fontFamily: GoogleFonts.inter().fontFamily,
                fontSize: widget.compact ? 16 : 17,
                fontWeight: FontWeight.w600,
                color: t.text,
              ),
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: t.text,
              // The pills sit on the hero photo; a dark backing keeps the
              // label at about 5.5:1 even over its brightest area.
              backgroundColor: Colors.black.withValues(alpha: .64),
              side: BorderSide(
                  color:
                      _hovered ? t.button : t.textMuted.withValues(alpha: .55)),
              minimumSize: Size(buttonWidth, buttonHeight),
              padding: EdgeInsets.symmetric(
                horizontal: widget.compact ? 8 : 14,
              ),
              shape: const StadiumBorder(),
            ),
          )
        : FilledButton(
            onPressed: onPressed,
            style: FilledButton.styleFrom(
              backgroundColor: t.button,
              foregroundColor: Colors.white,
              minimumSize: Size(buttonWidth, buttonHeight),
            ),
            child: Text(widget.label),
          );
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        transform: Matrix4.translationValues(0, _hovered ? -2 : 0, 0),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.full),
          boxShadow: _hovered
              ? [
                  BoxShadow(
                    color: t.button.withValues(alpha: 0.16),
                    blurRadius: 16,
                    offset: const Offset(0, 7),
                  )
                ]
              : const [],
        ),
        child: button,
      ),
    );
  }
}
