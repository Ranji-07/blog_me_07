import 'package:flutter/material.dart';
import 'package:portfolio/models/resume_content.dart';

class ResumePage extends StatelessWidget {
  final ResumeContent content;
  const ResumePage({super.key, required this.content});

  @override
  Widget build(BuildContext context) {
    const headingColor = Color(0xFF111111);
    const bodyColor = Color(0xFF404040);
    const accentColor = Color(0xFFE58B34);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          content.name,
          style: const TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w800,
            color: headingColor,
          ),
        ),
        if (content.headline.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(
            content.headline,
            style: const TextStyle(
              fontSize: 13,
              color: bodyColor,
              height: 1.5,
            ),
          ),
        ],
        const SizedBox(height: 6),
        const Text(
          'Portfolio contact details are available in the contact section.',
          style: TextStyle(
            fontSize: 12,
            color: bodyColor,
            height: 1.5,
          ),
        ),
        if (content.profile.isNotEmpty) ...[
          const SizedBox(height: 24),
          _ResumeSection(title: 'Profile', content: content.profile),
        ],
        if (content.experience.isNotEmpty) ...[
          const SizedBox(height: 18),
          _ResumeSection(
              title: 'Experience', content: content.experience.join('\n\n')),
        ],
        if (content.education.isNotEmpty) ...[
          const SizedBox(height: 18),
          _ResumeSection(
              title: 'Education', content: content.education.join('\n\n')),
        ],
        if (content.skills.isNotEmpty) ...[
          const SizedBox(height: 18),
          _ResumeSection(title: 'Skills', content: content.skills),
        ],
        const SizedBox(height: 18),
        const Text(
          'This preview summarizes the resume available for download.',
          style: TextStyle(
            fontSize: 11,
            color: accentColor,
            fontStyle: FontStyle.italic,
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'Share copies the public PDF link. Download saves the PDF using the browser default download location.',
          style: TextStyle(
            fontSize: 11,
            color: bodyColor,
            height: 1.5,
          ),
        ),
      ],
    );
  }
}

class _ResumeSection extends StatelessWidget {
  final String title;
  final String content;

  const _ResumeSection({
    required this.title,
    required this.content,
  });

  @override
  Widget build(BuildContext context) {
    const bodyColor = Color(0xFF404040);
    const accentColor = Color(0xFFE58B34);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title.toUpperCase(),
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.2,
            color: accentColor,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          height: 1,
          color: const Color(0xFFE6E1DA),
        ),
        const SizedBox(height: 10),
        Text(
          content,
          style: const TextStyle(
            fontSize: 12.5,
            color: bodyColor,
            height: 1.6,
          ),
        ),
      ],
    );
  }
}
