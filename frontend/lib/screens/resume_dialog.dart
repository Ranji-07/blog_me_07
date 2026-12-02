import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:portfolio/common/widgets/escape_dismiss.dart';
import 'package:portfolio/core/app_theme.dart';
import 'package:portfolio/models/resume_content.dart';
import 'package:portfolio/screens/widgets/resume/paper_motion.dart';
import 'package:portfolio/screens/widgets/resume/paper_transition.dart';
import 'package:portfolio/screens/widgets/resume/resume_buttons.dart';
import 'package:portfolio/screens/widgets/resume/resume_page.dart';
import 'package:portfolio/services/about_motion_preference.dart';
import 'package:portfolio/services/file_download.dart';
import 'package:portfolio/services/portfolio_api.dart';
import 'package:url_launcher/url_launcher.dart';

export 'package:portfolio/models/resume_content.dart';

class ResumePreviewDialog extends StatefulWidget {
  static const String _resumeAssetPath = 'assets/assets/V_P_Ranjith_resume.pdf';
  static const _publicResumeUrl =
      'https://ranji-07.github.io/blog_me_07/$_resumeAssetPath';
  static final Uri _resumeAssetUri = Uri.parse(_resumeAssetPath);

  final ResumeContent content;
  final bool reduced;
  final ValueChanged<PaperMotionKind> onMotion;
  final VoidCallback? onActionComplete;

  const ResumePreviewDialog({
    super.key,
    required this.content,
    required this.reduced,
    required this.onMotion,
    this.onActionComplete,
  });

  static Future<ResumeContent> _loadResumeContent() async {
    try {
      return ResumeContent.fromPortfolio(await PortfolioApi.fetchAll());
    } catch (_) {
      return ResumeContent.fallback();
    }
  }

  static Future<void> show(
    BuildContext context, {
    VoidCallback? onActionComplete,
  }) async {
    final motion = ValueNotifier<PaperMotionKind>(PaperMotionKind.open);
    final reduced = prefersReducedMotion(context);
    final content = await _loadResumeContent();
    if (!context.mounted) {
      motion.dispose();
      return;
    }
    try {
      await showGeneralDialog<void>(
        context: context,
        barrierDismissible: true,
        barrierLabel: 'Resume preview',
        barrierColor: Colors.black.withValues(alpha: 0.72),
        transitionDuration: Duration.zero,
        pageBuilder: (dialogContext, _, __) => PaperTransition(
          motion: motion,
          reduced: reduced,
          child: ResumePreviewDialog(
            content: content,
            reduced: reduced,
            onMotion: (kind) => motion.value = kind,
            onActionComplete: onActionComplete,
          ),
        ),
      );
    } finally {
      motion.dispose();
    }
  }

  @override
  State<ResumePreviewDialog> createState() => _ResumePreviewDialogState();
}

class _ResumePreviewDialogState extends State<ResumePreviewDialog> {
  bool _busy = false;
  bool _allowPop = false;

  void _pop() {
    if (!mounted) return;
    setState(() => _allowPop = true);
    Navigator.of(context).pop();
  }

  Future<void> _exit(PaperMotionKind kind) async {
    if (widget.reduced) {
      _pop();
      return;
    }
    setState(() => _busy = true);
    widget.onMotion(kind);
    await Future<void>.delayed(PaperMotion.length(kind));
    _pop();
  }

  Future<void> _close() async {
    if (_busy) return;
    await _exit(PaperMotionKind.close);
  }

  Future<void> _shareResume() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await Clipboard.setData(
          const ClipboardData(text: ResumePreviewDialog._publicResumeUrl));
    } on PlatformException {
      if (mounted) {
        setState(() => _busy = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Unable to copy resume link')),
        );
      }
      return;
    }
    widget.onActionComplete?.call();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Resume link copied')),
    );

    // Sharing keeps the real preview open: throw the paper away, then bring
    // the same accessible resume panel back with the opening clip.
    if (widget.reduced) {
      setState(() => _busy = false);
      return;
    }
    widget.onMotion(PaperMotionKind.share);
    await Future<void>.delayed(PaperMotion.length(PaperMotionKind.share));
    if (!mounted) return;
    widget.onMotion(PaperMotionKind.open);
    await Future<void>.delayed(PaperMotion.length(PaperMotionKind.open));
    if (!mounted) return;
    widget.onMotion(PaperMotionKind.none);
    setState(() => _busy = false);
  }

  Future<void> _savePdf() async {
    if (_busy) return;
    setState(() => _busy = true);
    final saved = await downloadFile(
      url: ResumePreviewDialog._resumeAssetPath,
      fileName: 'V_P_Ranjith_resume.pdf',
    );
    if (!mounted) return;

    if (saved) {
      widget.onActionComplete?.call();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Resume download started')),
      );
      await _exit(PaperMotionKind.download);
      return;
    }

    final launched = await launchUrl(
      ResumePreviewDialog._resumeAssetUri,
      webOnlyWindowName: '_blank',
    );
    if (!mounted) return;
    if (launched) {
      widget.onActionComplete?.call();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Opened resume PDF')),
      );
      await _exit(PaperMotionKind.download);
      return;
    }

    setState(() => _busy = false);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Unable to save resume PDF')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final dialogWidth = size.width < 760 ? size.width - 32 : 760.0;
    final pageWidth = size.width < 760 ? dialogWidth - 16 : 560.0;
    final pageHeight = pageWidth * 1.414;
    final maxPageHeight = size.height * 0.72;
    final effectivePageHeight =
        pageHeight > maxPageHeight ? maxPageHeight : pageHeight;
    final topInset = size.width < 760 ? 14.0 : 18.0;
    final sideInset = size.width < 760 ? 14.0 : 18.0;
    final bottomInset = size.width < 760 ? 18.0 : 22.0;

    return PopScope(
      canPop: _allowPop,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _close();
      },
      child: CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.escape): _close,
        },
        child: InitialFocus(
          child: Dialog(
            backgroundColor: Colors.transparent,
            insetPadding: const EdgeInsets.all(16),
            child: SizedBox(
              width: dialogWidth,
              height: size.height * 0.9,
              child: Center(
                child: SizedBox(
                  width: pageWidth,
                  height: effectivePageHeight,
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(AppRadius.md),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(AppRadius.md),
                            child: SingleChildScrollView(
                              padding:
                                  const EdgeInsets.fromLTRB(32, 32, 32, 96),
                              child: ResumePage(content: widget.content),
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        top: topInset,
                        right: sideInset,
                        child: ResumeFloatingIconButton(
                          icon: Icons.close_rounded,
                          tooltip: 'Close resume preview',
                          onTap: _close,
                        ),
                      ),
                      Positioned(
                        left: sideInset,
                        right: sideInset,
                        bottom: bottomInset,
                        child: IgnorePointer(
                          ignoring: _busy,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              ResumeActionButton(
                                label: 'Share',
                                icon: Icons.share_outlined,
                                onTap: _shareResume,
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              ResumeActionButton(
                                label: 'Download',
                                icon: Icons.download_rounded,
                                filled: true,
                                onTap: _savePdf,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
