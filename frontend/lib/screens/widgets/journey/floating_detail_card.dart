import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:portfolio/core/app_theme.dart';
import 'package:portfolio/models/journey_content.dart';
import 'package:portfolio/services/secure_link_opener.dart';

/// Frosted detail panel for one journey entry: a mostly solid tint of the
/// page colour over a blur, so text stays readable over any section behind.
class FloatingDetailCard extends StatefulWidget {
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
  State<FloatingDetailCard> createState() => _FloatingDetailCardState();
}

class _FloatingDetailCardState extends State<FloatingDetailCard> {
  final _scroll = ScrollController();
  bool _moreBelow = false;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_updateMoreBelow);
    WidgetsBinding.instance.addPostFrameCallback((_) => _updateMoreBelow());
  }

  @override
  void dispose() {
    _scroll
      ..removeListener(_updateMoreBelow)
      ..dispose();
    super.dispose();
  }

  void _updateMoreBelow() {
    if (!mounted || !_scroll.hasClients) return;
    final position = _scroll.position;
    final more = position.pixels < position.maxScrollExtent - 2;
    if (more != _moreBelow) setState(() => _moreBelow = more);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppTheme.of(context);
    final entry = widget.entry;
    final content = SingleChildScrollView(
      key: ValueKey('journey-details-${entry.sortDate}-${entry.title}'),
      controller: _scroll,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(entry.date, style: t.label.copyWith(fontSize: 11, color: t.button)),
        const SizedBox(height: 6),
        Text(entry.title, style: t.subheading.copyWith(fontSize: 16)),
        if (entry.organization.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(entry.organization, style: t.label),
        ],
        if (entry.description.isNotEmpty) ...[
          const SizedBox(height: 12),
          Text(entry.description, style: t.body.copyWith(fontSize: 13)),
        ],
        for (final item in entry.highlights)
          Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text('• $item', style: t.body.copyWith(fontSize: 12))),
        if (entry.technologies.isNotEmpty) ...[
          const SizedBox(height: 12),
          Text(entry.technologies.join(' · '),
              style: t.label.copyWith(fontSize: 12)),
        ],
        if (entry.link.isNotEmpty) ...[
          const SizedBox(height: 8),
          TextButton.icon(
              onPressed: () => openSecureExternalLink(entry.link),
              icon: const Icon(Icons.open_in_new_rounded, size: 14),
              label: const Text('View Credential')),
        ],
      ]),
    );
    return ClipRRect(
      key: const ValueKey('journey-floating-card'),
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.md),
            color: t.background.withValues(alpha: .86),
            border: Border.all(color: Colors.white.withValues(alpha: .10)),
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
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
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
                          style:
                              t.label.copyWith(fontSize: 11, color: t.button))),
                  IconButton(
                      tooltip: 'Close journey details',
                      visualDensity: VisualDensity.standard,
                      constraints:
                          const BoxConstraints.tightFor(width: 44, height: 44),
                      focusNode: widget.closeFocusNode,
                      onPressed: widget.onClose,
                      icon: const Icon(Icons.close_rounded, size: 20)),
                ]),
              ),
              Expanded(
                child: Stack(children: [
                  Positioned.fill(
                    child: Scrollbar(
                      controller: _scroll,
                      thumbVisibility: _moreBelow,
                      child: content,
                    ),
                  ),
                  // Fades the last lines while more content sits below, so a
                  // clipped entry reads as scrollable rather than cut off.
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    height: 36,
                    child: IgnorePointer(
                      child: AnimatedOpacity(
                        opacity: _moreBelow ? 1 : 0,
                        duration: const Duration(milliseconds: 150),
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                t.background.withValues(alpha: 0),
                                t.background,
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ]),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}
