import 'package:flutter/material.dart';
import 'package:portfolio/common/widgets/escape_dismiss.dart';
import 'package:portfolio/core/app_theme.dart';
import 'package:portfolio/core/responsive.dart';
import 'package:portfolio/models/project.dart';
import 'projects/project_deck_style.dart';
import 'projects/project_detail_sheet.dart';
import 'projects/projects_deck.dart';
import 'package:portfolio/services/secure_link_opener.dart';

class BlogWorkspaceEntry {
  final String title;
  final String path;
  final String status;
  final String url;

  const BlogWorkspaceEntry({
    required this.title,
    required this.path,
    required this.status,
    required this.url,
  });

  factory BlogWorkspaceEntry.fromJson(Map<String, dynamic> json) =>
      BlogWorkspaceEntry(
        title: json['title'] as String? ?? '',
        path: json['path'] as String? ?? '',
        status: json['status'] as String? ?? 'Planned',
        url: json['url'] as String? ?? '',
      );
}

class WorkWorkspaceSection extends StatelessWidget {
  final List<Project> projects;
  final List<BlogWorkspaceEntry> blogEntries;
  final ValueChanged<bool>? onProjectSheetVisibilityChanged;

  const WorkWorkspaceSection({
    super.key,
    required this.projects,
    required this.blogEntries,
    this.onProjectSheetVisibilityChanged,
  });

  @override
  Widget build(BuildContext context) {
    if (Responsive.isMobile(context)) {
      return ProjectsDeck(
          projects: projects,
          onSheetVisibilityChanged: onProjectSheetVisibilityChanged);
    }
    if (blogEntries.isEmpty) {
      return _ProjectsTerminal(projects: projects);
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final split = constraints.maxWidth >= 880;
        final projectsPanel = _ProjectsTerminal(projects: projects);
        final blogPanel = _BlogTerminal(entries: blogEntries);
        if (!split) {
          return Column(
            children: [
              projectsPanel,
              const SizedBox(height: AppSpacing.md),
              blogPanel,
            ],
          );
        }
        // Both desktop workspaces read as one paired surface. IntrinsicHeight
        // lets the shorter blog panel match the projects panel without adding
        // fixed empty space or changing their mobile layout.
        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(flex: 12, child: projectsPanel),
              const SizedBox(width: AppSpacing.md),
              Expanded(flex: 9, child: blogPanel),
            ],
          ),
        );
      },
    );
  }
}

class _ProjectsTerminal extends StatelessWidget {
  final List<Project> projects;
  const _ProjectsTerminal({required this.projects});

  @override
  Widget build(BuildContext context) => _TerminalFrame(
        title: '~/projects',
        trailing: 'workspace',
        child: _ProjectDirectory(projects: projects),
      );
}

class _BlogTerminal extends StatelessWidget {
  final List<BlogWorkspaceEntry> entries;
  const _BlogTerminal({required this.entries});

  @override
  Widget build(BuildContext context) => _TerminalFrame(
        title: '~/blog',
        trailing: 'workspace',
        child: _BlogDirectory(entries: entries),
      );
}

class _TerminalFrame extends StatelessWidget {
  final String title;
  final String? trailing;
  final Widget child;
  const _TerminalFrame({
    required this.title,
    required this.child,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final t = AppTheme.of(context);
    return Container(
      decoration: BoxDecoration(
        color: t.surface,
        border: Border.all(color: t.border),
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            height: 54,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: t.border))),
            child: Row(
              children: [
                _TerminalDots(),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                    child: Text(title,
                        style: t.subheading.copyWith(fontSize: 16))),
                if (trailing != null)
                  Text(trailing!, style: t.label.copyWith(fontSize: 11)),
              ],
            ),
          ),
          // The detail views are designed now, so the terminals are
          // interactive: project rows open the rich detail dialog and blog
          // rows show their publish status.
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: child,
          ),
        ],
      ),
    );
  }
}

class _TerminalDots extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final t = AppTheme.of(context);
    return Row(
      children: [
        _dot(t.button),
        const SizedBox(width: 5),
        _dot(t.textMuted.withValues(alpha: 0.65)),
        const SizedBox(width: 5),
        _dot(t.textMuted.withValues(alpha: 0.4)),
      ],
    );
  }

  Widget _dot(Color color) => Container(
        width: 9,
        height: 9,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      );
}

class _ProjectDirectory extends StatelessWidget {
  final List<Project> projects;
  const _ProjectDirectory({required this.projects});

  @override
  Widget build(BuildContext context) {
    final groups = <String, List<Project>>{
      'academic': [],
      'boodskap': [],
      'devops': [],
    };
    for (final project in projects) {
      final category = project.category.toLowerCase();
      final group = category == 'ai'
          ? 'academic'
          : category == 'mobile' || category == 'iot'
              ? 'boodskap'
              : 'devops';
      groups[group]!.add(project);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _PromptLine(),
        for (final entry in groups.entries)
          if (entry.value.isNotEmpty) ...[
            _DirectoryLabel(label: '${entry.key}/'),
            for (final project in entry.value) _ProjectRow(project: project),
          ],
        const SizedBox(height: AppSpacing.sm),
        const _TerminalNote(
          text:
              'Some work is private or hands-on; public links appear when available.',
        ),
      ],
    );
  }
}

class _BlogDirectory extends StatelessWidget {
  final List<BlogWorkspaceEntry> entries;
  const _BlogDirectory({required this.entries});

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _PromptLine(),
          for (final entry in entries) _BlogRow(entry: entry),
          const SizedBox(height: AppSpacing.sm),
          const _TerminalNote(
              text: 'Notes are listed here as they are ready to publish.'),
        ],
      );
}

class _PromptLine extends StatelessWidget {
  const _PromptLine();
  @override
  Widget build(BuildContext context) {
    final t = AppTheme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Text(r'$ ls', style: t.label.copyWith(color: t.button)),
    );
  }
}

class _DirectoryLabel extends StatelessWidget {
  final String label;
  const _DirectoryLabel({required this.label});
  @override
  Widget build(BuildContext context) {
    final t = AppTheme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 5, bottom: 3),
      child: Text('├── $label', style: t.label.copyWith(color: t.button)),
    );
  }
}

class _ProjectRow extends StatelessWidget {
  final Project project;
  const _ProjectRow({required this.project});

  @override
  Widget build(BuildContext context) {
    final t = AppTheme.of(context);
    return InkWell(
      onTap: () => _showProjectDetails(context, project),
      borderRadius: BorderRadius.circular(AppRadius.sm),
      child: SizedBox(
        height: 44,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  '└── ${_fileName(project.title)}',
                  overflow: TextOverflow.ellipsis,
                  style: t.label.copyWith(color: t.text),
                ),
              ),
              Text(
                'details',
                style: t.label.copyWith(fontSize: 11, color: t.textMuted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BlogRow extends StatelessWidget {
  final BlogWorkspaceEntry entry;
  const _BlogRow({required this.entry});

  @override
  Widget build(BuildContext context) {
    final t = AppTheme.of(context);
    return InkWell(
      onTap: () {
        if (entry.url.startsWith('https://')) {
          openSecureExternalLink(entry.url);
        } else {
          showDialog<void>(
            context: context,
            builder: (context) => EscapeDismiss(
              child: AlertDialog(
                title: Text(entry.title),
                content: const Text(
                    'This note is planned and will be published here later.'),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(context),
                      style: TextButton.styleFrom(
                        minimumSize: const Size(44, 44),
                        visualDensity: VisualDensity.standard,
                      ),
                      child: const Text('Close'))
                ],
              ),
            ),
          );
        }
      },
      borderRadius: BorderRadius.circular(AppRadius.sm),
      child: Padding(
        padding:
            const EdgeInsets.symmetric(vertical: 8, horizontal: AppSpacing.xs),
        child: Row(
          children: [
            Expanded(
                child: Text('├── ${entry.path}',
                    style: t.label.copyWith(color: t.text))),
            Text(entry.status,
                style: t.label.copyWith(fontSize: 11, color: t.textMuted)),
          ],
        ),
      ),
    );
  }
}

class _TerminalNote extends StatelessWidget {
  final String text;
  const _TerminalNote({required this.text});
  @override
  Widget build(BuildContext context) => Text(
        text,
        style: AppTheme.of(context).label.copyWith(fontSize: 10),
      );
}

String _fileName(String value) => value
    .toLowerCase()
    .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
    .replaceAll(RegExp(r'^-+|-+$'), '');

Future<void> _showProjectDetails(BuildContext context, Project project) {
  final description = project.description.isEmpty
      ? project.shortDescription
      : project.description;
  return showDialog<void>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: .72),
    builder: (dialogContext) => EscapeDismiss(
      child: Dialog(
        // Shares the deck's surface system so the desktop dialog matches the
        // mobile detail sheet.
        backgroundColor: ProjectDeckStyle.raised,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          side: const BorderSide(color: ProjectDeckStyle.hairline),
        ),
        child: SizedBox(
          width: 480,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Semantics(
                            namesRoute: true,
                            header: true,
                            child: Text(project.title,
                                style: ProjectDeckStyle.heading(size: 20)),
                          ),
                          if (project.period.isNotEmpty ||
                              project.association.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Text(
                                [
                                  if (project.period.isNotEmpty)
                                    project.period,
                                  if (project.association.isNotEmpty)
                                    project.association,
                                ].join('  ·  '),
                                style: ProjectDeckStyle.mono(size: 11),
                              ),
                            ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(dialogContext),
                      tooltip: 'Close project details',
                      iconSize: 22,
                      style: IconButton.styleFrom(
                        minimumSize: const Size(44, 44),
                        foregroundColor: ProjectDeckStyle.text,
                      ),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Flexible(
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(project.category.toUpperCase(),
                            style: ProjectDeckStyle.mono(
                                    size: 11, color: ProjectDeckStyle.accent)
                                .copyWith(letterSpacing: 1.5)),
                        const SizedBox(height: AppSpacing.sm),
                        Text(description, style: ProjectDeckStyle.body()),
                        ProjectRichBody(project: project),
                        if (project.bullets.isNotEmpty) ...[
                          const SizedBox(height: AppSpacing.md),
                          Text('What it does',
                              style: ProjectDeckStyle.heading(size: 16)),
                          const SizedBox(height: AppSpacing.sm),
                          for (final bullet in project.bullets.take(3))
                            Padding(
                              padding:
                                  const EdgeInsets.only(bottom: AppSpacing.sm),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Padding(
                                    padding: EdgeInsets.only(top: 8, right: 12),
                                    child: DecoratedBox(
                                      decoration: BoxDecoration(
                                          color: ProjectDeckStyle.accent,
                                          shape: BoxShape.circle),
                                      child: SizedBox.square(dimension: 5),
                                    ),
                                  ),
                                  Expanded(
                                      child: Text(bullet,
                                          style: ProjectDeckStyle.body())),
                                ],
                              ),
                            ),
                        ],
                        ProjectLinksRow(project: project),
                        if (project.technologies.isNotEmpty) ...[
                          const SizedBox(height: AppSpacing.md),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              for (final technology in project.technologies)
                                ProjectStackChip(technology: technology),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                      onPressed: () => Navigator.pop(dialogContext),
                      style: TextButton.styleFrom(
                        minimumSize: const Size(44, 44),
                        visualDensity: VisualDensity.standard,
                      ),
                      child: const Text('Close')),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
