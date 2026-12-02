import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:portfolio/core/app_theme.dart';
import 'package:portfolio/models/technology.dart';
import 'package:portfolio/screens/widgets/about/technology_icon.dart';

/// Compact core-stack grid for the About story column: icons only, resting
/// muted gray. Hover, keyboard focus, or a tap reveals the technology's
/// original brand colours together with a floating name tooltip that lives
/// in the overlay, so revealing a name never shifts the grid. Accessible
/// names stay attached to each icon for screen readers.
class CoreStackIcons extends StatelessWidget {
  final List<Technology> technologies;
  const CoreStackIcons({super.key, required this.technologies});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        for (final technology in technologies)
          _CoreStackIcon(technology: technology),
      ],
    );
  }
}

class _CoreStackIcon extends StatefulWidget {
  final Technology technology;
  const _CoreStackIcon({required this.technology});

  @override
  State<_CoreStackIcon> createState() => _CoreStackIconState();
}

class _CoreStackIconState extends State<_CoreStackIcon> {
  final _portal = OverlayPortalController();
  final _link = LayerLink();
  bool _hover = false;
  bool _focused = false;
  bool _tapped = false;
  bool _shown = false;

  void _update() {
    final show = _hover || _focused || _tapped;
    if (show == _shown) return;
    setState(() => _shown = show);
    if (show) {
      _portal.show();
    } else {
      _portal.hide();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: widget.technology.canonicalName,
      button: true,
      child: OverlayPortal(
        controller: _portal,
        overlayChildBuilder: _tooltip,
        child: CompositedTransformTarget(
          link: _link,
          child: FocusableActionDetector(
            shortcuts: const {
              SingleActivator(LogicalKeyboardKey.enter): ActivateIntent(),
              SingleActivator(LogicalKeyboardKey.space): ActivateIntent(),
            },
            actions: {
              ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: (_) {
                _tapped = !_tapped;
                _update();
                return null;
              }),
            },
            onFocusChange: (hasFocus) {
              _focused = hasFocus;
              _update();
            },
            child: MouseRegion(
              cursor: SystemMouseCursors.click,
              onEnter: (_) {
                _hover = true;
                _update();
              },
              onExit: (_) {
                _hover = false;
                _update();
              },
              child: GestureDetector(
                onTap: () {
                  // Touch reveals on tap; a second tap tucks it away again.
                  _tapped = !_tapped;
                  _update();
                },
                child: ExcludeSemantics(
                  child: SizedBox(
                    width: 48,
                    height: 48,
                    child: Center(
                      child: TechnologyIcon(
                        technology: widget.technology,
                        size: 34,
                        selected: _shown,
                        removeServiceBackground: true,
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

  Widget _tooltip(BuildContext context) {
    final t = AppTheme.of(context);
    return UnconstrainedBox(
      child: CompositedTransformFollower(
        link: _link,
        showWhenUnlinked: false,
        targetAnchor: Alignment.topCenter,
        followerAnchor: Alignment.bottomCenter,
        offset: const Offset(0, -6),
        child: IgnorePointer(
          child: ExcludeSemantics(
            // The accessible name already lives on the icon itself.
            child: Container(
              constraints: const BoxConstraints(maxWidth: 160),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: t.isDark ? AppColors.overlayDark : t.card,
                borderRadius: BorderRadius.circular(AppRadius.sm),
                border: Border.all(color: t.border),
              ),
              child: Text(
                widget.technology.canonicalName,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: aboutMono(t, size: 11, color: t.text),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
