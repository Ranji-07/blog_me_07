import 'json_read.dart';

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
    final technologies = readStrings(json['stack'] ?? json['technologies']);
    final summary =
        readOptionalString(json['summary']) ?? readString(json['description']);
    final screenshots = readStrings(json['images']);
    final screenshot = readOptionalString(json['screenshot']) ??
        (screenshots.isEmpty ? null : screenshots.first);

    final sections = readMaps(json['sections'])
        .map((item) => ProjectSection(
              label: readString(item['label']),
              text: readString(item['text']),
            ))
        .where((section) => section.label.isNotEmpty)
        .toList();

    final subProjects = readMaps(json['sub_projects'])
        .map((item) => ProjectSubProject(
              name: readString(item['name']),
              description: readString(item['description']),
              github: readString(item['github']),
              images: readStrings(item['images']),
            ))
        .where((subProject) => subProject.name.isNotEmpty)
        .toList();

    final links = readMaps(json['links'])
        .map((item) => ProjectLink(
              label: readString(item['label']),
              url: readString(item['url']),
            ))
        .where((link) =>
            link.label.isNotEmpty &&
            (link.url.startsWith('https://') || link.url.startsWith('http://')))
        .toList();

    return Project(
      id: readInt(json['id']) ?? 0,
      title: readString(json['title']),
      category: readString(json['category']),
      shortDescription: readString(json['short_description']),
      description: readOptionalString(json['description']) ?? summary,
      technologies: technologies,
      githubUrl: readString(json['github']),
      demoUrl: readString(json['live_demo']),
      stackLine: readOptionalString(json['stackLine']) ??
          readOptionalString(json['stack_line']) ??
          technologies.take(2).join(' · '),
      summary: summary,
      bullets:
          readStrings(json['bullets'] ?? json['features']).take(3).toList(),
      stack: technologies,
      screenshot: screenshot == null || screenshot.trim().isEmpty
          ? null
          : screenshot.trim(),
      iconKey: readOptionalString(json['iconKey']) ??
          readOptionalString(json['icon_key']) ??
          'nodes',
      period: readString(json['period']),
      association: readString(json['timeline_parent']),
      paragraphs: readStrings(json['paragraphs']),
      sections: sections,
      subProjects: subProjects,
      links: links,
    );
  }
}
