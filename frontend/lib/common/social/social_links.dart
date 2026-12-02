import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:portfolio/core/app_theme.dart';
import 'package:portfolio/services/about_motion_preference.dart';
import 'package:portfolio/services/secure_link_opener.dart';
import 'package:url_launcher/url_launcher.dart';

import 'contact_dialog_parts.dart';
import 'contact_icon_button.dart';

export 'contact_footer_line.dart';

class ContactLinksSection extends StatelessWidget {
  final String email;
  final String githubUrl;
  final String linkedinUrl;
  final double spacing;
  final bool showLabels;
  final WrapAlignment alignment;
  final Future<void> Function()? onResumeTap;
  final bool compact;
  final bool evenlySpaced;

  const ContactLinksSection({
    super.key,
    required this.email,
    required this.githubUrl,
    required this.linkedinUrl,
    required this.spacing,
    this.showLabels = false,
    this.alignment = WrapAlignment.center,
    this.onResumeTap,
    this.compact = false,
    this.evenlySpaced = false,
  });

  Future<void> _copyValue(
    BuildContext context,
    String label,
    String value,
  ) async {
    if (value.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$label is not available yet')),
      );
      return;
    }

    await Clipboard.setData(ClipboardData(text: value));
    if (!context.mounted) {
      return;
    }

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('✓ $label copied'),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  String _externalTooltip(String label, String value) {
    if (value.trim().isEmpty) {
      return label;
    }
    return '$value\nOpens in a new tab';
  }

  Uri? _validatedExternalUri(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      return null;
    }

    final uri = Uri.tryParse(trimmed);
    if (uri == null || !uri.hasScheme || !uri.hasAuthority) {
      return null;
    }

    if (uri.scheme.toLowerCase() != 'https') {
      return null;
    }

    return uri;
  }

  Future<void> _launchUri(BuildContext context, Uri uri) async {
    final launched = await launchUrl(
      uri,
      webOnlyWindowName: '_blank',
    );

    if (!launched && context.mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Unable to open this link right now'),
            duration: Duration(seconds: 2),
          ),
        );
    }
  }

  Future<void> _openExternal(BuildContext context, String value) async {
    final uri = _validatedExternalUri(value);
    if (uri == null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('This external link is unavailable or invalid'),
            duration: Duration(seconds: 2),
          ),
        );
      return;
    }

    final launched = await openSecureExternalLink(uri.toString());
    if (!launched && context.mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Unable to open this link right now'),
            duration: Duration(seconds: 2),
          ),
        );
    }
  }

  String get _mailSubject => 'Portfolio enquiry';

  String get _mailBody =>
      'Hello,\n\nI found your portfolio and would like to connect about ';

  String _maskedEmail(String value) {
    final parts = value.trim().split('@');
    if (parts.length != 2 || parts.first.length < 5) return value;
    final local = parts.first;
    return '${local.substring(0, 3)}********${local.substring(local.length - 1)}@${parts.last}';
  }

  Future<void> _openQuickEmail(BuildContext context, _MailApp app) async {
    if (email.trim().isEmpty) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Email address is not available yet'),
            duration: Duration(seconds: 2),
          ),
        );
      return;
    }

    final query = <String, String>{
      'subject': _mailSubject,
      'body': _mailBody,
    };
    final mailUri = switch (app) {
      _MailApp.defaultApp => Uri(
          scheme: 'mailto',
          path: email,
          queryParameters: query,
        ),
      _MailApp.gmail => Uri.https('mail.google.com', '/mail/', {
          'view': 'cm',
          'fs': '1',
          'to': email,
          'su': _mailSubject,
          'body': _mailBody,
        }),
      _MailApp.outlook => Uri.https(
          'outlook.office.com',
          '/mail/deeplink/compose',
          {
            'to': email,
            ...query,
          },
        ),
    };

    await _launchUri(context, mailUri);
  }

  Future<void> _showMailAppPicker(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        final t = AppTheme.of(sheetContext);
        return SafeArea(
          child: Container(
            margin: const EdgeInsets.all(AppSpacing.md),
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: t.card,
              borderRadius: BorderRadius.circular(AppRadius.lg),
              border: Border.all(color: t.border),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Choose your mail app', style: t.subheading),
                const SizedBox(height: AppSpacing.xs),
                Text(
                    'Your message will open with the recipient and a draft ready.',
                    style: t.body.copyWith(fontSize: 13)),
                const SizedBox(height: AppSpacing.md),
                MailAppOption(
                  icon: Icons.open_in_new_rounded,
                  title: 'Default mail app',
                  subtitle: 'Use your device email preference',
                  onTap: () async {
                    Navigator.pop(sheetContext);
                    await _openQuickEmail(context, _MailApp.defaultApp);
                  },
                ),
                MailAppOption(
                  icon: Icons.mail_outline_rounded,
                  title: 'Gmail',
                  subtitle: 'Open a Gmail compose window',
                  onTap: () async {
                    Navigator.pop(sheetContext);
                    await _openQuickEmail(context, _MailApp.gmail);
                  },
                ),
                MailAppOption(
                  icon: Icons.mark_email_read_outlined,
                  title: 'Outlook',
                  subtitle: 'Open an Outlook compose window',
                  onTap: () async {
                    Navigator.pop(sheetContext);
                    await _openQuickEmail(context, _MailApp.outlook);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _showEmailDialog(BuildContext context) {
    final reduced = prefersReducedMotion(context);
    return showGeneralDialog<void>(
      context: context,
      barrierLabel: 'Email',
      barrierDismissible: true,
      barrierColor: Colors.black.withValues(alpha: 0.72),
      transitionDuration:
          reduced ? Duration.zero : const Duration(milliseconds: 220),
      pageBuilder: (_, __, ___) => const SizedBox.shrink(),
      transitionBuilder: (dialogContext, animation, _, __) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
        );

        return Transform.scale(
          scale: Tween<double>(begin: 0.94, end: 1).evaluate(curved),
          child: Opacity(
            opacity: curved.value,
            child: ContactActionDialog(
              title: "Let's talk.",
              description:
                  'Have an idea, opportunity, or just want to connect?',
              statusLabel: 'Open to opportunities',
              body: EmailAddressAction(
                email: email.isEmpty
                    ? 'Email address available on request'
                    : _maskedEmail(email),
                onCopy: () => _copyValue(context, 'Email', email),
                onSend: () async {
                  Navigator.of(dialogContext).pop();
                  await _showMailAppPicker(context);
                },
              ),
              primaryLabel: 'Send email',
              showPrimaryAction: false,
              onPrimaryTap: () async {
                Navigator.of(dialogContext).pop();
                await _showMailAppPicker(context);
              },
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final buttons = <Widget>[
      ContactIconButton(
        semanticLabel: 'Email',
        compact: compact,
        tooltip: email.isEmpty ? 'Email' : email,
        actionLabel: showLabels ? 'Email' : null,
        icon: Icons.mail_outline_rounded,
        showBackground: false,
        enabled: email.trim().isNotEmpty,
        onPrimaryTap: () => _showEmailDialog(context),
        onSecondaryTap: () => _copyValue(
          context,
          'Email',
          email,
        ),
        onLongPress: () => _copyValue(context, 'Email', email),
      ),
      ContactIconButton(
        semanticLabel: 'GitHub',
        compact: compact,
        tooltip: _externalTooltip('GitHub', githubUrl),
        actionLabel: showLabels ? 'GitHub' : null,
        faIcon: FontAwesomeIcons.github,
        showBackground: false,
        enabled: githubUrl.trim().isNotEmpty,
        onPrimaryTap: () => _openExternal(context, githubUrl),
        onSecondaryTap: () => _copyValue(
          context,
          'GitHub profile',
          githubUrl,
        ),
        onLongPress: () => _copyValue(context, 'GitHub profile', githubUrl),
      ),
      ContactIconButton(
        semanticLabel: 'LinkedIn',
        compact: compact,
        tooltip: _externalTooltip('LinkedIn', linkedinUrl),
        actionLabel: showLabels ? 'LinkedIn' : null,
        faIcon: FontAwesomeIcons.linkedinIn,
        showBackground: false,
        enabled: linkedinUrl.trim().isNotEmpty,
        onPrimaryTap: () => _openExternal(context, linkedinUrl),
        onSecondaryTap: () => _copyValue(
          context,
          'LinkedIn profile',
          linkedinUrl,
        ),
        onLongPress: () => _copyValue(context, 'LinkedIn profile', linkedinUrl),
      ),
      if (onResumeTap != null)
        ContactIconButton(
          semanticLabel: 'View Resume',
          tooltip: 'View Resume',
          actionLabel: showLabels ? 'Resume' : null,
          icon: Icons.article_outlined,
          showBackground: false,
          compact: compact,
          onPrimaryTap: onResumeTap!,
          onSecondaryTap: onResumeTap!,
        ),
    ];
    if (evenlySpaced) {
      return Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: buttons);
    }
    return Wrap(
        alignment: alignment,
        spacing: spacing,
        runSpacing: 12,
        children: buttons);
  }
}

enum _MailApp { defaultApp, gmail, outlook }
