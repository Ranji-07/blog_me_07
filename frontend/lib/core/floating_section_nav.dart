import 'package:flutter/material.dart';

import 'app_navigation.dart';
import 'app_theme.dart';

/// Shows the section shortcuts and Resume after the hero.
const bool kSectionNavEnabled = true;

/// Text links for desktop: About / Work / Contact plus Resume.
class FloatingTopNav extends StatelessWidget {
  final PortfolioSection current;
  final ValueChanged<PortfolioSection> onSelect;
  final VoidCallback onResumeTap;

  const FloatingTopNav({
    super.key,
    required this.current,
    required this.onSelect,
    required this.onResumeTap,
  });

  @override
  Widget build(BuildContext context) => Positioned(
        top: 28,
        right: 32,
        child: Wrap(
          spacing: AppSpacing.xl,
          children: [
            _TopNavText(
                label: 'About',
                active: current == PortfolioSection.about,
                onTap: () => onSelect(PortfolioSection.about)),
            _TopNavText(
                label: 'Work',
                active: current == PortfolioSection.projects,
                onTap: () => onSelect(PortfolioSection.projects)),
            _TopNavText(
                label: 'Contact',
                active: current == PortfolioSection.contact,
                onTap: () => onSelect(PortfolioSection.contact)),
            _TopNavText(label: 'Resume', active: false, onTap: onResumeTap),
          ],
        ),
      );
}

/// Icon row for mobile: person / work / mail plus the resume article.
class FloatingMobileNav extends StatelessWidget {
  final PortfolioSection current;
  final ValueChanged<PortfolioSection> onSelect;
  final VoidCallback onResumeTap;
  final bool showResumeDone;

  const FloatingMobileNav({
    super.key,
    required this.current,
    required this.onSelect,
    required this.onResumeTap,
    required this.showResumeDone,
  });

  @override
  Widget build(BuildContext context) {
    final t = AppTheme.of(context);
    final buttonSize = MediaQuery.sizeOf(context).width <= 340 ? 44.0 : 48.0;
    return Positioned(
      top: 18,
      right: 16,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _NavIcon(
              label: 'About',
              size: buttonSize,
              icon: Icons.person_outline_rounded,
              active: current == PortfolioSection.about,
              color: t.button,
              onTap: () => onSelect(PortfolioSection.about)),
          _NavIcon(
              label: 'Work',
              size: buttonSize,
              icon: Icons.work_outline_rounded,
              active: current == PortfolioSection.projects,
              color: t.button,
              onTap: () => onSelect(PortfolioSection.projects)),
          _NavIcon(
              label: 'Contact',
              size: buttonSize,
              icon: Icons.mail_outline_rounded,
              active: current == PortfolioSection.contact,
              color: t.button,
              onTap: () => onSelect(PortfolioSection.contact)),
          _NavIcon(
              label: 'Resume',
              size: buttonSize,
              customIcon: showResumeDone
                  ? const Icon(Icons.download_done_outlined)
                  : const Icon(Icons.article_outlined),
              active: showResumeDone,
              color: t.button,
              onTap: onResumeTap),
        ],
      ),
    );
  }
}

class _TopNavText extends StatefulWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;
  const _TopNavText(
      {required this.label, required this.active, required this.onTap});

  @override
  State<_TopNavText> createState() => _TopNavTextState();
}

class _TopNavTextState extends State<_TopNavText> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final t = AppTheme.of(context);
    final highlighted = widget.active || _hovered;
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        decoration: BoxDecoration(
          color: highlighted ? t.buttonSoft : Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadius.full),
        ),
        child: TextButton(
          onPressed: widget.onTap,
          style: TextButton.styleFrom(
            minimumSize: const Size(48, 48),
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          ),
          child: Text(
            widget.label,
            style: t.label.copyWith(color: highlighted ? t.button : t.text),
          ),
        ),
      ),
    );
  }
}

class _NavIcon extends StatelessWidget {
  final String label;
  final double size;
  final IconData? icon;
  final Widget? customIcon;
  final bool active;
  final Color color;
  final VoidCallback onTap;
  const _NavIcon(
      {required this.label,
      required this.size,
      this.icon,
      this.customIcon,
      required this.active,
      required this.color,
      required this.onTap})
      : assert(icon != null || customIcon != null);

  @override
  Widget build(BuildContext context) {
    final t = AppTheme.of(context);
    return IconButton(
      onPressed: onTap,
      tooltip: label,
      constraints: BoxConstraints.tightFor(width: size, height: size),
      color: active ? color : t.text,
      icon: customIcon ?? Icon(icon),
    );
  }
}
