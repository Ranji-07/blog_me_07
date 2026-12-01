/// One labelled highlight inside a sectioned project description
/// (for example the AI surveillance system's six-step story).
class ProjectSection {
  final String label;
  final String text;

  const ProjectSection({required this.label, required this.text});
}

/// A repository-backed sub-project inside a composite portfolio entry.
class ProjectSubProject {
  final String name;
  final String description;
  final String github;
  final List<String> images;

  const ProjectSubProject({
    required this.name,
    required this.description,
    this.github = '',
    this.images = const [],
  });
}

/// A labelled external link shown in a project's links row.
class ProjectLink {
  final String label;
  final String url;

  const ProjectLink({required this.label, required this.url});
}

class Project {
  final int id;
  final String title;
  final String category;
  final String shortDescription;
  final String description;
  final List<String> technologies;
  final String githubUrl;
  final String demoUrl;
  final String stackLine;
  final String summary;
  final List<String> bullets;
  final List<String> stack;
  final String? screenshot;
  final String iconKey;
  final String period;
  final String association;
  final List<String> paragraphs;
  final List<ProjectSection> sections;
  final List<ProjectSubProject> subProjects;
  final List<ProjectLink> links;

  const Project({
    required this.id,
    required this.title,
    required this.category,
    this.shortDescription = '',
    this.description = '',
    this.technologies = const [],
    this.githubUrl = '',
    this.demoUrl = '',
    this.stackLine = '',
    this.summary = '',
    this.bullets = const [],
    this.stack = const [],
    this.screenshot,
    this.iconKey = 'nodes',
    this.period = '',
    this.association = '',
    this.paragraphs = const [],
    this.sections = const [],
    this.subProjects = const [],
    this.links = const [],
  });

  factory Project.fromJson(Map<String, dynamic> json) {
    List<String> strings(dynamic value) =>
        (value is List ? value : const []).whereType<String>().toList();
    final technologies = strings(json['stack'] ?? json['technologies']);
    final summary =
        json['summary'] as String? ?? json['description'] as String? ?? '';
    final screenshots = strings(json['images']);
    final screenshot = json['screenshot'] as String? ??
        (screenshots.isEmpty ? null : screenshots.first);

    List<Map<String, dynamic>> objectList(dynamic value) =>
        (value is List ? value : const [])
            .whereType<Map>()
            .map((item) => Map<String, dynamic>.from(item))
            .toList();

    final sections = objectList(json['sections'])
        .map((item) => ProjectSection(
              label: item['label'] as String? ?? '',
              text: item['text'] as String? ?? '',
            ))
        .where((section) => section.label.isNotEmpty)
        .toList();

    final subProjects = objectList(json['sub_projects'])
        .map((item) => ProjectSubProject(
              name: item['name'] as String? ?? '',
              description: item['description'] as String? ?? '',
              github: item['github'] as String? ?? '',
              images: strings(item['images']),
            ))
        .where((subProject) => subProject.name.isNotEmpty)
        .toList();

    final links = objectList(json['links'])
        .map((item) => ProjectLink(
              label: item['label'] as String? ?? '',
              url: item['url'] as String? ?? '',
            ))
        .where((link) =>
            link.label.isNotEmpty &&
            (link.url.startsWith('https://') || link.url.startsWith('http://')))
        .toList();

    return Project(
      id: json['id'] as int? ?? 0,
      title: json['title'] as String? ?? '',
      category: json['category'] as String? ?? '',
      shortDescription: json['short_description'] as String? ?? '',
      description: json['description'] as String? ?? summary,
      technologies: technologies,
      githubUrl: json['github'] as String? ?? '',
      demoUrl: json['live_demo'] as String? ?? '',
      stackLine: json['stackLine'] as String? ??
          json['stack_line'] as String? ??
          technologies.take(2).join(' · '),
      summary: summary,
      bullets: strings(json['bullets'] ?? json['features']).take(3).toList(),
      stack: technologies,
      screenshot: screenshot == null || screenshot.trim().isEmpty
          ? null
          : screenshot.trim(),
      iconKey:
          json['iconKey'] as String? ?? json['icon_key'] as String? ?? 'nodes',
      period: json['period'] as String? ?? '',
      association: json['timeline_parent'] as String? ?? '',
      paragraphs: strings(json['paragraphs']),
      sections: sections,
      subProjects: subProjects,
      links: links,
    );
  }
}
