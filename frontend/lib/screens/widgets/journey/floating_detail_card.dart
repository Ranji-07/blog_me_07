import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:portfolio/core/app_theme.dart';
import 'package:portfolio/models/journey_content.dart';
import 'package:portfolio/services/secure_link_opener.dart';

/// Frosted-glass detail panel for one journey entry: backdrop blur, a
/// transparent fill, and a hairline border — no opaque card background, so
/// the section behind stays visible around the details.
class FloatingDetailCard extends StatelessWidget {
  final JourneyEvent entry;
  final VoidCallback onClose;

  /// Focus target for the close button; the timeline focuses it when the
  /// panel is shown so keyboard users land inside the panel and Escape
  /// always has a live focus path.
  final FocusNode? closeFocusNode;

  const FloatingDetailCard({
    super.key,
    required this.entry,
    required this.onClose,
    this.closeFocusNode,
  });

  @override
  Widget build(BuildContext context) {
    final t = AppTheme.of(context);
    return ClipRRect(
      key: const ValueKey('journey-floating-card'),
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.md),
            // The 3% fill is intentionally subtle; the shadow keeps the panel
            // readable over whatever the section behind happens to be.
            color: Colors.white.withValues(alpha: .03),
            border: Border.all(color: Colors.white.withValues(alpha: .08)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: .35),
                blurRadius: 28,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Material(
            type: MaterialType.transparency,
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(left: 16, right: 4),
                    child: Row(children: [
                      Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                              color: t.button, shape: BoxShape.circle)),
                      const SizedBox(width: 8),
                      Expanded(
                          child: Text(entry.kind.toUpperCase(),
                              style: t.label
                                  .copyWith(fontSize: 11, color: t.button))),
                      IconButton(
                          tooltip: 'Close journey details',
                          focusNode: closeFocusNode,
                          onPressed: onClose,
                          icon: const Icon(Icons.close_rounded, size: 20)),
                    ]),
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      key: ValueKey(
                          'journey-details-${entry.sortDate}-${entry.title}'),
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                        Text(entry.date,
                            style:
                                t.label.copyWith(fontSize: 11, color: t.button)),
                        const SizedBox(height: 6),
                        Text(entry.title,
                            style: t.subheading.copyWith(fontSize: 16)),
                        if (entry.organization.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(entry.organization, style: t.label),
                        ],
                        if (entry.description.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          Text(entry.description,
                              style: t.body.copyWith(fontSize: 13)),
                        ],
                        for (final item in entry.highlights)
                          Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Text('• $item',
                                  style:
                                      t.body.copyWith(fontSize: 12))),
                        if (entry.technologies.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          Text(entry.technologies.join(' · '),
                              style: t.label.copyWith(fontSize: 12)),
                        ],
                        if (entry.link.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          TextButton.icon(
                              onPressed: () =>
                                  openSecureExternalLink(entry.link),
                              icon:
                                  const Icon(Icons.open_in_new_rounded, size: 14),
                              label: const Text('View Credential')),
                        ],
                      ]),
                    ),
                  ),
                ]),
          ),
        ),
      ),
    );
  }
}
