import 'dart:async';

import 'package:flutter/material.dart';
import 'package:portfolio/core/app_theme.dart';
import 'package:portfolio/core/responsive.dart';
import 'package:portfolio/screens/resume_dialog.dart';

/// The labelled resume shortcut in the landing's top-right corner: opens the
/// preview dialog and briefly confirms after a share or download.
class LandingResumeButton extends StatefulWidget {
  const LandingResumeButton({super.key});

  @override
  State<LandingResumeButton> createState() => _LandingResumeButtonState();
}

class _LandingResumeButtonState extends State<LandingResumeButton> {
  Timer? _confirmTimer;
  bool _done = false;
  // Keyboard focus shows a persistent accent border: the pill is keyboard
  // operable, so the focus state must stay visible too.
  bool _focused = false;

  @override
  void dispose() {
    _confirmTimer?.cancel();
    super.dispose();
  }

  void _showResume() {
    ResumePreviewDialog.show(context, onActionComplete: () {
      _confirmTimer?.cancel();
      setState(() => _done = true);
      _confirmTimer = Timer(const Duration(seconds: 2), () {
        if (mounted) setState(() => _done = false);
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = AppTheme.of(context);
    final mobile = Responsive.isMobile(context);
    return Semantics(
      button: true,
      child: Tooltip(
        message: 'View Resume',
        excludeFromSemantics: true,
        child: InkWell(
          onTap: _showResume,
          onFocusChange: (hasFocus) {
            if (hasFocus != _focused) setState(() => _focused = hasFocus);
          },
          borderRadius: BorderRadius.circular(AppRadius.full),
          child: Container(
            padding: EdgeInsets.symmetric(
                horizontal: mobile ? 13 : 14, vertical: mobile ? 10 : 9),
            constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadius.full),
              border: Border.all(
                  color: _focused ? t.button : t.border,
                  width: _focused ? 1.5 : 1),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  _done ? Icons.check_rounded : Icons.article_outlined,
                  size: mobile ? 17 : 18,
                  color: _done ? AppColors.success : t.text,
                ),
                const SizedBox(width: 7),
                Text(
                  _done ? 'Saved' : 'Resume',
                  semanticsLabel: 'View Resume',
                  style: t.label.copyWith(
                    color: t.text,
                    fontSize: mobile ? 12 : 13,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
