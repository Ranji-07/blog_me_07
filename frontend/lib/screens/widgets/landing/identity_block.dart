import 'package:flutter/material.dart';
import 'package:portfolio/core/app_theme.dart';
import 'package:portfolio/core/responsive.dart';

class IdentityBlock extends StatefulWidget {
  final String name;
  final String? avatarUrl;
  final String fontFamily;
  final double fontSize;
  final double fontWeight;

  const IdentityBlock({
    super.key,
    required this.name,
    required this.avatarUrl,
    required this.fontFamily,
    required this.fontSize,
    required this.fontWeight,
  });

  @override
  State<IdentityBlock> createState() => _IdentityBlockState();
}

class _IdentityBlockState extends State<IdentityBlock> {
  @override
  Widget build(BuildContext context) {
    final t = AppTheme.of(context);
    final isMobile = Responsive.isMobile(context);
    final avatarSize = isMobile ? 32.0 : 42.0;
    final initials = widget.name
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .take(2)
        .map((part) => part[0])
        .join()
        .toUpperCase();
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.all(1.5),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: t.button.withValues(alpha: .82)),
          ),
          child: ClipOval(
            child: SizedBox(
              width: avatarSize,
              height: avatarSize,
              child: widget.avatarUrl == null
                  ? Image.asset(
                      'assets/profile_avatar.jpg',
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) =>
                          _AvatarFallback(initials: initials),
                    )
                  : Image.network(
                      widget.avatarUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Image.asset(
                        'assets/profile_avatar.jpg',
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) =>
                            _AvatarFallback(initials: initials),
                      ),
                    ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Text(
          widget.name,
          style: t.subheading.copyWith(
            fontFamily: widget.fontFamily,
            fontSize: widget.fontSize,
            fontWeight: FontWeight.lerp(
              FontWeight.w100,
              FontWeight.w900,
              (widget.fontWeight - 100) / 800,
            ),
          ),
        ),
      ],
    );
  }
}

class _AvatarFallback extends StatelessWidget {
  final String initials;

  const _AvatarFallback({required this.initials});

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppTheme.of(context).button,
      child: Center(
        child: Text(
          initials.isEmpty ? 'VP' : initials,
          style:
              const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}
