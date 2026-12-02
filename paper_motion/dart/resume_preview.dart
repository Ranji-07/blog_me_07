import 'dart:ui';
import 'package:flutter/material.dart';

/// ---------- 1. RESUME DATA (replace with text from your real PDF) ----------
class ResumeEntry {
  final String title; // "Software Development Engineer — Buddi.AI"
  final String period; // "Nov 2025 - Present"
  final List<String> points;
  const ResumeEntry(this.title, this.period, this.points);
}

class ResumeSection {
  final String heading; // "PROFILE", "EXPERIENCE", ...
  final String? paragraph; // for plain text sections
  final List<ResumeEntry> entries; // for experience / education / projects
  final List<String> chips; // for skills / certifications
  const ResumeSection(this.heading,
      {this.paragraph, this.entries = const [], this.chips = const []});
}

class ResumeData {
  static const name = 'Ranjith V P';
  static const headline = 'Software Development Engineer • Cloud Engineer • India';
  static const note = 'Portfolio contact details are available in the contact section.';

  static const sections = <ResumeSection>[
    ResumeSection('PROFILE', paragraph: 'TODO: paste summary from resume PDF'),
    ResumeSection('EXPERIENCE', entries: [
      ResumeEntry('Software Development Engineer — Buddi.AI', 'Nov 2025 - Present',
          ['TODO: bullet 1', 'TODO: bullet 2']),
    ]),
    ResumeSection('EDUCATION', entries: [
      ResumeEntry('TODO: Degree — College', 'TODO: years', ['CGPA 7']),
    ]),
    ResumeSection('SKILLS', chips: ['Python', 'AWS', 'Kubernetes', 'Terraform', 'Jenkins']),
    ResumeSection('CERTIFICATIONS', chips: ['GenAI Certification', 'DevOps Certification']),
  ];
}

/// ---------- 2. OPEN THE PREVIEW ----------
Future<void> showResumePreview(BuildContext context) {
  return showGeneralDialog(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Resume',
    barrierColor: Colors.transparent, // blur is drawn by the dialog itself
    transitionDuration: const Duration(milliseconds: 220),
    pageBuilder: (_, __, ___) => const ResumePreview(),
    transitionBuilder: (_, anim, __, child) => FadeTransition(
      opacity: CurvedAnimation(parent: anim, curve: Curves.easeOut),
      child: ScaleTransition(
        scale: Tween(begin: .97, end: 1.0)
            .animate(CurvedAnimation(parent: anim, curve: Curves.easeOut)),
        child: child,
      ),
    ),
  );
}

/// ---------- 3. THE BLURRED RESUME PANEL ----------
class ResumePreview extends StatelessWidget {
  const ResumePreview({super.key});

  static const accent = Color(0xFFFFA45B);

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Blurs the whole page behind the dialog
        Positioned.fill(
          child: GestureDetector(
            onTap: () => Navigator.pop(context),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
              child: Container(color: Colors.black.withOpacity(.45)),
            ),
          ),
        ),
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720, maxHeight: 780),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(.08), // frosted glass
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: Colors.white.withOpacity(.14)),
                    ),
                    child: Material(
                      type: MaterialType.transparency,
                      child: Stack(
                        children: [
                          _content(context),
                          _closeButton(context),
                          _bottomBar(),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _content(BuildContext context) {
    final body = TextStyle(
        color: Colors.white.withOpacity(.82), fontSize: 15, height: 1.6);
    return SingleChildScrollView(
      // extra bottom padding so text never hides under Share/Download
      padding: const EdgeInsets.fromLTRB(36, 36, 36, 110),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(ResumeData.name,
              style: const TextStyle(
                  color: Colors.white, fontSize: 36, fontWeight: FontWeight.w500)),
          const SizedBox(height: 14),
          Text(ResumeData.headline, style: body.copyWith(fontSize: 17)),
          const SizedBox(height: 6),
          Text(ResumeData.note, style: body.copyWith(fontSize: 13, color: Colors.white54)),
          for (final s in ResumeData.sections) ...[
            const SizedBox(height: 28),
            Text(s.heading,
                style: const TextStyle(
                    color: accent, fontWeight: FontWeight.w700, letterSpacing: .6)),
            const SizedBox(height: 8),
            Divider(color: Colors.white.withOpacity(.15), height: 1),
            const SizedBox(height: 14),
            if (s.paragraph != null) Text(s.paragraph!, style: body),
            for (final e in s.entries) ...[
              Text(e.title,
                  style: body.copyWith(color: Colors.white, fontWeight: FontWeight.w600)),
              Text(e.period, style: body.copyWith(color: Colors.white54, fontSize: 13)),
              const SizedBox(height: 4),
              for (final p in e.points)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text('•  $p', style: body),
                ),
              const SizedBox(height: 18),
            ],
            if (s.chips.isNotEmpty)
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final c in s.chips)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: accent.withOpacity(.5)),
                      ),
                      child: Text(c, style: body.copyWith(fontSize: 13)),
                    ),
                ],
              ),
          ],
        ],
      ),
    );
  }

  Widget _closeButton(BuildContext context) => Positioned(
        top: 16,
        right: 16,
        child: InkWell(
          onTap: () => Navigator.pop(context),
          customBorder: const CircleBorder(),
          child: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.black.withOpacity(.5),
              border: Border.all(color: Colors.white24),
            ),
            child: const Icon(Icons.close, color: Colors.white, size: 20),
          ),
        ),
      );

  // Fades content out at the bottom, then pins the buttons on top of the fade
  Widget _bottomBar() => Positioned(
        left: 0,
        right: 0,
        bottom: 0,
        child: IgnorePointer(
          ignoring: false,
          child: Container(
            height: 96,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.transparent, Colors.black.withOpacity(.55)],
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _pill(Icons.share, 'Share', () {/* share_plus */}),
                const SizedBox(width: 12),
                _pill(Icons.download, 'Download', () {/* url_launcher -> resume.pdf */}),
              ],
            ),
          ),
        ),
      );

  Widget _pill(IconData icon, String label, VoidCallback onTap) => ElevatedButton.icon(
        onPressed: onTap,
        icon: Icon(icon, size: 18),
        label: Text(label),
        style: ElevatedButton.styleFrom(
          backgroundColor: accent,
          foregroundColor: Colors.black,
          shape: const StadiumBorder(),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
        ),
      );
}
