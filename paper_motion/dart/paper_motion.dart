// Paper-motion resume preview.
//
// Flow
//   open      Resume tapped -> crumpled ball flies in from the top-right and unfolds
//             into the page; the real (scrollable) resume panel fades in on top of it.
//   share     Share tapped  -> page is crumpled and thrown off to the top-right.
//   download  Download      -> page folds and drops toward the bottom (download tray).
//   close     X / tap outside -> page crumples into a ball and is thrown into the dustbin.
//
// Setup
//   1. Copy assets/paper/{open,share,download,close}.webp into your project and add to pubspec.yaml:
//        flutter:
//          assets:
//            - assets/paper/
//   2. Put this file next to resume_preview.dart (it reuses ResumeData / ResumeSection / ResumeEntry).
//   3. Call:  showResumePaper(context, onShare: ..., onDownload: ...);
//
// The clips are transparent animated WebP (1280x720). The page inside them is scaled so it lands
// exactly on the resume panel, whatever the screen size.

import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';

import 'resume_preview.dart'; // ResumeData, ResumeSection, ResumeEntry

enum PaperClip { open, share, download, close }

class PaperMotion {
  PaperMotion._();

  static const frames = <PaperClip, int>{
    PaperClip.open: 34,
    PaperClip.share: 28,
    PaperClip.download: 28,
    PaperClip.close: 48,
  };
  static const frameMs = 42; // frame duration stored in the WebP files
  static const videoAspect = 16 / 9;

  // The flat page inside the 1280x720 render, as fractions of the frame
  // (measured from the last frame of open.webp).
  static const pageLeft = 0.3445;
  static const pageTop = 0.1694;
  static const pageWidth = 0.3109;
  static const pageHeight = 0.7472;
  static const pageAspect = (pageWidth * 1280) / (pageHeight * 720); // ~0.74 (width / height)

  static Duration length(PaperClip c) => Duration(milliseconds: frames[c]! * frameMs);
  static AssetImage image(PaperClip c) => AssetImage('assets/paper/${c.name}.webp');

  /// Call once early (e.g. when the portfolio loads) so the first click has no hitch.
  static void precache(BuildContext context) {
    for (final c in PaperClip.values) {
      unawaited(precacheImage(image(c), context));
    }
  }
}

Future<void> showResumePaper(
  BuildContext context, {
  VoidCallback? onShare,
  VoidCallback? onDownload,
}) {
  PaperMotion.precache(context);
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: false,
    barrierLabel: 'Resume',
    barrierColor: Colors.transparent,
    transitionDuration: Duration.zero,
    pageBuilder: (_, __, ___) => ResumePaperDialog(onShare: onShare, onDownload: onDownload),
  );
}

class ResumePaperDialog extends StatefulWidget {
  const ResumePaperDialog({super.key, this.onShare, this.onDownload});

  final VoidCallback? onShare;
  final VoidCallback? onDownload;

  @override
  State<ResumePaperDialog> createState() => _ResumePaperDialogState();
}

class _ResumePaperDialogState extends State<ResumePaperDialog> {
  static final _played = <PaperClip>{};

  PaperClip? _clip; // clip currently on screen
  int _run = 0; // changes every play so the Image restarts
  bool _panel = false; // real resume panel visible
  bool _fade = false; // whole dialog fading out
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _play(PaperClip.open, panelAt: 0.86, removeAtEnd: true);
    });
  }

  Future<void> _play(PaperClip c, {double? panelAt, bool removeAtEnd = false}) async {
    final img = PaperMotion.image(c);
    // An animated image that was played before would resume instead of restart.
    if (_played.contains(c)) await img.evict();
    _played.add(c);
    if (!mounted) return;
    setState(() {
      _clip = c;
      _run++;
    });
    final len = PaperMotion.length(c);
    if (panelAt != null) {
      Future.delayed(len * panelAt, () {
        if (mounted) setState(() => _panel = true);
      });
    }
    if (removeAtEnd) {
      // small safety margin so a looping codec can never flash frame 0 again
      Future.delayed(len - const Duration(milliseconds: 60), () {
        if (mounted && _clip == c) setState(() => _clip = null);
      });
    }
  }

  Future<void> _exit(PaperClip c, [VoidCallback? action]) async {
    if (_busy) return;
    _busy = true;
    setState(() => _panel = false); // panel fades; the clip's flat page sits right under it
    action?.call(); // share / download happens while the paper is thrown
    await _play(c);
    await Future<void>.delayed(PaperMotion.length(c) + const Duration(milliseconds: 150));
    if (!mounted) return;
    setState(() => _fade = true);
    await Future<void>.delayed(const Duration(milliseconds: 240));
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, box) {
      var panelH = (box.maxHeight * 0.86).clamp(0.0, 900.0);
      var panelW = panelH * PaperMotion.pageAspect;
      final maxW = box.maxWidth * 0.94;
      if (panelW > maxW) {
        panelW = maxW;
        panelH = panelW / PaperMotion.pageAspect;
      }
      final cx = box.maxWidth / 2;
      final cy = box.maxHeight / 2;

      // Scale the render so its flat page is exactly the panel size, then centre the page.
      final vh = panelH / PaperMotion.pageHeight;
      final vw = vh * PaperMotion.videoAspect;
      final left = cx - (PaperMotion.pageLeft + PaperMotion.pageWidth / 2) * vw;
      final top = cy - (PaperMotion.pageTop + PaperMotion.pageHeight / 2) * vh;

      return Material(
        type: MaterialType.transparency,
        child: AnimatedOpacity(
          opacity: _fade ? 0 : 1,
          duration: const Duration(milliseconds: 240),
          child: Stack(
            children: [
              // blurred portfolio behind everything; tapping outside = close into the bin
              Positioned.fill(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _exit(PaperClip.close),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
                    child: const ColoredBox(color: Color(0x8C000000)),
                  ),
                ),
              ),
              // the 3D paper clip
              if (_clip != null)
                Positioned(
                  left: left,
                  top: top,
                  width: vw,
                  height: vh,
                  child: IgnorePointer(
                    child: Image(
                      key: ValueKey('${_clip!.name}#$_run'),
                      image: PaperMotion.image(_clip!),
                      fit: BoxFit.fill,
                      gaplessPlayback: true,
                      filterQuality: FilterQuality.medium,
                    ),
                  ),
                ),
              // the real resume, exactly on top of the flat page
              Positioned(
                left: cx - panelW / 2,
                top: cy - panelH / 2,
                width: panelW,
                height: panelH,
                child: IgnorePointer(
                  ignoring: !_panel,
                  child: AnimatedOpacity(
                    opacity: _panel ? 1 : 0,
                    duration: Duration(milliseconds: _panel ? 140 : 90),
                    child: _PaperPanel(
                      onClose: () => _exit(PaperClip.close),
                      onShare: () => _exit(PaperClip.share, widget.onShare),
                      onDownload: () => _exit(PaperClip.download, widget.onDownload),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }
}

/// The resume itself, styled like the rendered paper (off-white, dark text, orange headings).
class _PaperPanel extends StatelessWidget {
  const _PaperPanel({required this.onClose, required this.onShare, required this.onDownload});

  final VoidCallback onClose;
  final VoidCallback onShare;
  final VoidCallback onDownload;

  static const paper = Color(0xFFF7F4EE);
  static const ink = Color(0xFF141416);
  static const body = Color(0xFF3E3E42);
  static const mute = Color(0xFF78787C);
  static const accent = Color(0xFFE8862B);
  static const accentBtn = Color(0xFFFFA45B);

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: paper,
        boxShadow: [BoxShadow(color: Color(0x66000000), blurRadius: 40, offset: Offset(0, 18))],
      ),
      child: Stack(
        children: [
          _content(),
          Positioned(top: 14, right: 14, child: _closeButton()),
          Positioned(left: 0, right: 0, bottom: 0, child: _bottomBar()),
        ],
      ),
    );
  }

  Widget _content() {
    const text = TextStyle(color: body, fontSize: 14.5, height: 1.6);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(36, 36, 36, 100),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(ResumeData.name,
              style: TextStyle(color: ink, fontSize: 34, fontWeight: FontWeight.w500)),
          const SizedBox(height: 12),
          const Text(ResumeData.headline, style: text),
          const SizedBox(height: 4),
          Text(ResumeData.note, style: text.copyWith(fontSize: 12, color: mute)),
          for (final s in ResumeData.sections) ...[
            const SizedBox(height: 26),
            Text(s.heading,
                style: const TextStyle(color: accent, fontWeight: FontWeight.w700, letterSpacing: .6)),
            const SizedBox(height: 8),
            const Divider(color: Color(0xFFCDC8C0), height: 1),
            const SizedBox(height: 12),
            if (s.paragraph != null) Text(s.paragraph!, style: text),
            for (final e in s.entries) ...[
              Text(e.title, style: text.copyWith(color: ink, fontWeight: FontWeight.w600)),
              Text(e.period, style: text.copyWith(color: mute, fontSize: 12.5)),
              const SizedBox(height: 4),
              for (final p in e.points)
                Padding(padding: const EdgeInsets.only(bottom: 4), child: Text('•  $p', style: text)),
              const SizedBox(height: 16),
            ],
            if (s.chips.isNotEmpty)
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final c in s.chips)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: accent),
                      ),
                      child: Text(c, style: text.copyWith(fontSize: 12.5)),
                    ),
                ],
              ),
          ],
        ],
      ),
    );
  }

  Widget _closeButton() => InkWell(
        onTap: onClose,
        customBorder: const CircleBorder(),
        child: Container(
          width: 40,
          height: 40,
          decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFF111111)),
          child: const Icon(Icons.close, color: Colors.white, size: 18),
        ),
      );

  Widget _bottomBar() => Container(
        height: 90,
        alignment: Alignment.center,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0x00F7F4EE), paper],
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _pill(Icons.share, 'Share', onShare),
            const SizedBox(width: 12),
            _pill(Icons.download, 'Download', onDownload),
          ],
        ),
      );

  Widget _pill(IconData icon, String label, VoidCallback onTap) => ElevatedButton.icon(
        onPressed: onTap,
        icon: Icon(icon, size: 18),
        label: Text(label),
        style: ElevatedButton.styleFrom(
          backgroundColor: accentBtn,
          foregroundColor: Colors.black,
          elevation: 0,
          shape: const StadiumBorder(),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 15),
        ),
      );
}
