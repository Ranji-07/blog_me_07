import 'package:flutter/material.dart';
import 'package:portfolio/core/app_theme.dart';

class MailAppOption extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Future<void> Function() onTap;

  const MailAppOption({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final t = AppTheme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.sm),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              border: Border.all(color: t.border),
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Row(
              children: [
                Icon(icon, color: t.button),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: t.label.copyWith(color: t.text)),
                      const SizedBox(height: 2),
                      Text(subtitle, style: t.label.copyWith(fontSize: 11)),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: t.textMuted),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class EmailAddressAction extends StatefulWidget {
  final String email;
  final Future<void> Function() onCopy;
  final Future<void> Function() onSend;
  const EmailAddressAction(
      {super.key,
      required this.email,
      required this.onCopy,
      required this.onSend});

  @override
  State<EmailAddressAction> createState() => _EmailAddressActionState();
}

class _EmailAddressActionState extends State<EmailAddressAction> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final t = AppTheme.of(context);
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: Container(
        width: double.infinity,
        padding:
            const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 10),
        decoration: BoxDecoration(
          color: t.surface.withValues(alpha: 0.7),
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: t.button.withValues(alpha: 0.42)),
        ),
        child: Row(
          children: [
            Icon(Icons.mail_outline_rounded, size: 18, color: t.button),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: InkWell(
                onTap: widget.onSend,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 160),
                  child: Text(
                    _hovered ? 'Send email  →' : widget.email,
                    key: ValueKey(_hovered),
                    overflow: TextOverflow.ellipsis,
                    style: t.subheading.copyWith(
                      color: _hovered ? t.button : t.text,
                      decoration: TextDecoration.none,
                    ),
                  ),
                ),
              ),
            ),
            IconButton(
              onPressed: widget.onCopy,
              tooltip: 'Copy email',
              icon: Icon(Icons.content_copy_outlined,
                  size: 17, color: t.textMuted),
            ),
          ],
        ),
      ),
    );
  }
}

class ContactActionDialog extends StatelessWidget {
  final String title;
  final String description;
  final String? statusLabel;
  final Widget? body;
  final String primaryLabel;
  final bool showPrimaryAction;
  final Future<void> Function() onPrimaryTap;

  const ContactActionDialog({
    super.key,
    required this.title,
    required this.description,
    this.statusLabel,
    required this.primaryLabel,
    this.showPrimaryAction = true,
    required this.onPrimaryTap,
    this.body,
  });

  @override
  Widget build(BuildContext context) {
    final t = AppTheme.of(context);
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: Container(
          margin: const EdgeInsets.all(20),
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.md,
            AppSpacing.lg,
            AppSpacing.lg,
          ),
          decoration: BoxDecoration(
            color: t.card,
            borderRadius: BorderRadius.circular(AppRadius.xl),
            border: Border.all(color: t.border),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.24),
                blurRadius: 28,
                offset: const Offset(0, 18),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    if (statusLabel != null) ...[
                      Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: AppColors.success,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 7),
                      Text(statusLabel!,
                          style: t.label
                              .copyWith(color: t.textMuted, fontSize: 11)),
                    ],
                    const Spacer(),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      tooltip: 'Close',
                      constraints:
                          const BoxConstraints.tightFor(width: 44, height: 44),
                      visualDensity: VisualDensity.standard,
                      padding: EdgeInsets.zero,
                      icon: Icon(Icons.close_rounded, color: t.textMuted),
                    ),
                  ],
                ),
                Text(title,
                    style: t.subheading.copyWith(
                      color: t.text,
                      fontSize: 20,
                      decoration: TextDecoration.none,
                    )),
                const SizedBox(height: AppSpacing.sm),
                Text(description,
                    style: t.body.copyWith(decoration: TextDecoration.none)),
                if (body != null) ...[
                  const SizedBox(height: AppSpacing.lg),
                  body!,
                ],
                if (showPrimaryAction) ...[
                  const SizedBox(height: AppSpacing.xl),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      FilledButton.icon(
                        onPressed: onPrimaryTap,
                        style: FilledButton.styleFrom(
                          backgroundColor: t.button,
                          foregroundColor: Colors.black,
                          minimumSize: const Size.fromHeight(52),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppRadius.full),
                          ),
                        ),
                        icon: const Icon(Icons.send_rounded, size: 18),
                        label: Text('$primaryLabel  →'),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Center(
                          child: Text('Click the address to copy',
                              style: t.label.copyWith(fontSize: 11))),
                    ],
                  ),
                ] else
                  const SizedBox(height: AppSpacing.sm),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
