import 'package:flutter/material.dart';
import 'package:portfolio/core/app_theme.dart';
import 'package:portfolio/core/responsive.dart';

class ContactFooterLine extends StatelessWidget {
  final String ownerName;
  final int? buildYear;
  final String builtWith;
  final String appVersion;
  final String note;
  final double? fontSize;

  const ContactFooterLine({
    super.key,
    required this.ownerName,
    required this.buildYear,
    required this.builtWith,
    required this.appVersion,
    required this.note,
    this.fontSize,
  });

  @override
  Widget build(BuildContext context) {
    final t = AppTheme.of(context);
    final isMobile = Responsive.isMobile(context);
    // Mobile keeps the line quiet and single-line: just the attribution and
    // the build note. The version and long description wrap on a 390px
    // screen, so they stay on the wider layouts that have room for them.
    final parts = <String>[
      if (buildYear != null || ownerName.trim().isNotEmpty)
        '© ${buildYear?.toString() ?? ''} ${ownerName.trim()}'.trim(),
      if (builtWith.trim().isNotEmpty) 'Built with ${builtWith.trim()}',
      if (!isMobile && appVersion.trim().isNotEmpty)
        'Version ${appVersion.trim()}',
      if (!isMobile && note.trim().isNotEmpty) note.trim(),
    ];

    return Center(
      child: Text(
        parts.join(' • '),
        textAlign: TextAlign.center,
        softWrap: true,
        style: (isMobile ? t.body : t.label).copyWith(
          color: t.text,
          fontSize: fontSize ?? (isMobile ? 12 : 13),
        ),
      ),
    );
  }
}
