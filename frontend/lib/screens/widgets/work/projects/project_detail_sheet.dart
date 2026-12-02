import 'package:flutter/material.dart';
import 'package:portfolio/models/project.dart';
import 'package:portfolio/services/secure_link_opener_stub.dart';
import 'project_artwork.dart';
import 'project_deck_style.dart';

class ProjectDetailSheet extends StatefulWidget {
  final Project project;
  final bool reducedMotion;
  final VoidCallback onOpened;
  const ProjectDetailSheet(
      {super.key,
      required this.project,
      required this.reducedMotion,
      required this.onOpened});

  @override
  State<ProjectDetailSheet> createState() => _ProjectDetailSheetState();
}

class _ProjectDetailSheetState extends State<ProjectDetailSheet> {
  Animation<double>? _animation;
  bool _announced = false;

  void _status(AnimationStatus status) {
    if (status == AnimationStatus.completed && !_announced) {
      _announced = true;
      widget.onOpened();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final next = ModalRoute.of(context)?.animation;
    if (next != _animation) {
      _animation?.removeStatusListener(_status);
      _animation = next;
      next?.addStatusListener(_status);
      if (next?.isCompleted ?? true) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _status(AnimationStatus.completed);
        });
      }
    }
  }

  @override
  void dispose() {
    _animation?.removeStatusListener(_status);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final project = widget.project;
    return DraggableScrollableSheet(
      initialChildSize: .9,
      minChildSize: .35,
      maxChildSize: .9,
      expand: false,
      builder: (context, scrollController) => ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        child: ColoredBox(
          color: ProjectDeckStyle.surface,
          child: Column(children: [
            Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                child: Column(children: [
                  Container(
                      width: 34,
                      height: 4,
                      decoration: BoxDecoration(
                          color: ProjectDeckStyle.muted,
                          borderRadius: BorderRadius.circular(8))),
                  const SizedBox(height: 18),
                  Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Expanded(
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                          Text(project.category.toUpperCase(),
                              style: ProjectDeckStyle.mono()
                                  .copyWith(letterSpacing: 1.5)),
                          const SizedBox(height: 6),
                          Semantics(
                              header: true,
                              child: Text(project.title,
                                  style: ProjectDeckStyle.heading(size: 24))),
                          if (project.period.isNotEmpty ||
                              project.association.isNotEmpty) ...[
                            const SizedBox(height: 6),
                            Text(
                                [
                                  if (project.period.isNotEmpty) project.period,
                                  if (project.association.isNotEmpty)
                                    project.association,
                                ].join('  ·  '),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: ProjectDeckStyle.mono(size: 11)),
                          ],
                        ])),
                    const SizedBox(width: 12),
                    TextButton(
                        onPressed: () => Navigator.pop(context),
                        style: TextButton.styleFrom(
                            foregroundColor: ProjectDeckStyle.text,
                            minimumSize: const Size(44, 44),
                            visualDensity: VisualDensity.standard,
                            backgroundColor: ProjectDeckStyle.raised,
                            shape: const StadiumBorder(
                                side: BorderSide(
                                    color: ProjectDeckStyle.hairline))),
                        child: Text('Close ✕',
                            style: ProjectDeckStyle.mono(
                                color: ProjectDeckStyle.text))),
                  ]),
                ])),
            Expanded(
                child: SingleChildScrollView(
              controller: scrollController,
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                          height: 190,
                          width: double.infinity,
                          child: ClipRRect(
                              borderRadius: BorderRadius.circular(14),
                              child: ProjectArtwork(
                                  screenshot: project.screenshot,
                                  iconKey: project.iconKey,
                                  centred: true,
                                  reducedMotion: widget.reducedMotion))),
                      const SizedBox(height: 22),
                      Text(project.summary, style: ProjectDeckStyle.body()),
                      ProjectRichBody(project: project),
                      if (project.bullets.isNotEmpty) ...[
                        const SizedBox(height: 26),
                        Text('What it does',
                            style: ProjectDeckStyle.heading(size: 18)),
                        const SizedBox(height: 12),
                        for (final bullet in project.bullets.take(3))
                          Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Padding(
                                        padding:
                                            EdgeInsets.only(top: 8, right: 12),
                                        child: DecoratedBox(
                                            decoration: BoxDecoration(
                                                color: ProjectDeckStyle.accent,
                                                shape: BoxShape.circle),
                                            child:
                                                SizedBox.square(dimension: 5))),
                                    Expanded(
                                        child: Text(bullet,
                                            style: ProjectDeckStyle.body())),
                                  ])),
                      ],
                      if (ProjectLinksRow.entriesFor(project).isNotEmpty) ...[
                        const SizedBox(height: 8),
                        ProjectLinksRow(project: project),
                      ],
                      if (project.stack.isNotEmpty) ...[
                        const SizedBox(height: 22),
                        Text('Built with',
                            style: ProjectDeckStyle.heading(size: 18)),
                        const SizedBox(height: 12),
                        Wrap(spacing: 8, runSpacing: 8, children: [
                          for (final technology in project.stack)
                            ProjectStackChip(technology: technology),
                        ]),
                      ],
                    ],
                  ),
                ),
              ),
            )),
          ]),
        ),
      ),
    );
  }
}

/// The long-form description blocks a project can carry, shared by the mobile
/// detail sheet and the desktop project dialog so both read identically:
/// narrative paragraphs, labelled sections, and repository-backed sub-projects.
class ProjectRichBody extends StatelessWidget {
  final Project project;
  const ProjectRichBody({super.key, required this.project});

  @override
  Widget build(BuildContext context) {
    final project = this.project;
    final blocks = <Widget>[
      for (final paragraph in project.paragraphs) ...[
        const SizedBox(height: 14),
        Text(paragraph, style: ProjectDeckStyle.body()),
      ],
      for (final section in project.sections) ...[
        const SizedBox(height: 18),
        Text(section.label.toUpperCase(),
            style:
                ProjectDeckStyle.mono(size: 11, color: ProjectDeckStyle.accent)
                    .copyWith(letterSpacing: 1.2)),
        const SizedBox(height: 5),
        Text(section.text, style: ProjectDeckStyle.body()),
      ],
      for (final subProject in project.subProjects) ...[
        const SizedBox(height: 24),
        _SubProjectBlock(subProject: subProject),
      ],
    ];
    if (blocks.isEmpty) return const SizedBox.shrink();
    return Column(
        crossAxisAlignment: CrossAxisAlignment.start, children: blocks);
  }
}

class _SubProjectBlock extends StatelessWidget {
  final ProjectSubProject subProject;
  const _SubProjectBlock({required this.subProject});

  @override
  Widget build(BuildContext context) {
    final subProject = this.subProject;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
      decoration: BoxDecoration(
          color: ProjectDeckStyle.raised,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: ProjectDeckStyle.hairline)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(subProject.name, style: ProjectDeckStyle.heading(size: 16)),
          const SizedBox(height: 8),
          Text(subProject.description, style: ProjectDeckStyle.body(size: 13)),
          if (subProject.images.isNotEmpty) ...[
            const SizedBox(height: 14),
            Row(
              children: [
                for (var i = 0; i < subProject.images.length; i++) ...[
                  if (i > 0) const SizedBox(width: 10),
                  Expanded(
                      child: ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Image.asset(subProject.images[i],
                              height: 110,
                              fit: BoxFit.cover,
                              excludeFromSemantics: true))),
                ],
              ],
            ),
          ],
          if (subProject.github.startsWith('https://')) ...[
            const SizedBox(height: 12),
            TextButton.icon(
              onPressed: () => openSecureExternalLink(subProject.github),
              style: TextButton.styleFrom(
                  foregroundColor: ProjectDeckStyle.text,
                  backgroundColor: ProjectDeckStyle.raised,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  shape: const StadiumBorder(
                      side: BorderSide(color: ProjectDeckStyle.hairline))),
              icon: const Icon(Icons.code_rounded, size: 16),
              label: Text('Repository',
                  style: ProjectDeckStyle.mono(
                      size: 11, color: ProjectDeckStyle.text)),
            ),
          ],
        ],
      ),
    );
  }
}

/// The entry's labelled links (supplied `links`, the live showcase page, and
/// the primary repository when it is not already listed), rendered as one
/// wrapping row of outline buttons with tooltips and accessible names.
class ProjectLinksRow extends StatelessWidget {
  final Project project;
  const ProjectLinksRow({super.key, required this.project});

  static List<ProjectLink> entriesFor(Project project) {
    final entries = <ProjectLink>[...project.links];
    if (project.demoUrl.startsWith('https://') &&
        !entries.any((link) => link.url == project.demoUrl)) {
      entries.add(ProjectLink(
          label: project.demoUrl.contains('/showcase/')
              ? 'Live page'
              : 'Live demo',
          url: project.demoUrl));
    }
    if (project.githubUrl.startsWith('https://') &&
        !entries.any((link) => link.url == project.githubUrl)) {
      entries.add(ProjectLink(label: 'Repository', url: project.githubUrl));
    }
    return entries;
  }

  @override
  Widget build(BuildContext context) {
    final entries = entriesFor(project);
    if (entries.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 18),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final link in entries)
            Semantics(
              label: 'Open ${link.label} in a new tab',
              child: Tooltip(
                message: link.url,
                excludeFromSemantics: true,
                child: OutlinedButton.icon(
                  onPressed: () => openSecureExternalLink(link.url),
                  style: OutlinedButton.styleFrom(
                      foregroundColor: ProjectDeckStyle.text,
                      side: const BorderSide(color: ProjectDeckStyle.hairline),
                      shape: const StadiumBorder(),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 8)),
                  icon: Icon(_iconFor(link.label),
                      size: 16, color: ProjectDeckStyle.accent),
                  label: Text(link.label,
                      semanticsLabel: '',
                      style: ProjectDeckStyle.mono(
                          size: 11, color: ProjectDeckStyle.text)),
                ),
              ),
            ),
        ],
      ),
    );
  }

  static IconData _iconFor(String label) {
    final normalized = label.toLowerCase();
    if (normalized.contains('github') || normalized.contains('repository')) {
      return Icons.code_rounded;
    }
    if (normalized.contains('live')) {
      return Icons.open_in_new_rounded;
    }
    if (normalized.contains('website') || normalized.contains('site')) {
      return Icons.language_rounded;
    }
    return Icons.link_rounded;
  }
}

/// A single "Built with" chip, shared by the mobile detail sheet and the
/// desktop project dialog so both render identically.
class ProjectStackChip extends StatelessWidget {
  final String technology;
  const ProjectStackChip({super.key, required this.technology});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
          color: ProjectDeckStyle.raised,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: ProjectDeckStyle.hairline)),
      child: Text(technology,
          style: ProjectDeckStyle.mono(color: ProjectDeckStyle.text)),
    );
  }
}
