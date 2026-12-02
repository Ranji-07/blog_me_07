import 'journey_content.dart';
import 'json_read.dart';

/// Preview content derived from the same portfolio config the public site
/// reads, so the resume summary can never drift from the CMS.
class ResumeContent {
  final String name;
  final String headline;
  final String profile;
  final List<String> experience;
  final List<String> education;
  final String skills;

  const ResumeContent({
    required this.name,
    required this.headline,
    required this.profile,
    required this.experience,
    required this.education,
    required this.skills,
  });

  factory ResumeContent.fromPortfolio(Map<String, dynamic> portfolio) {
    final about = readMap(portfolio['about']);
    final contact = readMap(portfolio['contact']);
    final journey = readMap(portfolio['journey']);
    final events = JourneyContent.fromJson(journey).events;

    final roles = readStrings(about['roles']);
    var currentTitle = '';
    for (final event in events) {
      if (event.isCurrent && event.title.isNotEmpty) currentTitle = event.title;
    }
    final location = readString(contact['location']);
    final headlineParts = <String>[
      if (currentTitle.isNotEmpty) currentTitle,
      if (roles.isNotEmpty && roles.first != currentTitle) roles.first,
      if (location.isNotEmpty) location,
    ];

    final aboutMe = readStrings(about['about_me']);
    final profile = aboutMe.isEmpty ? '' : aboutMe.first;

    final experience = <String>[];
    final education = <String>[];
    for (final event in events) {
      final entry = [
        if (event.title.isNotEmpty)
          event.organization.isEmpty
              ? event.title
              : '${event.title} — ${event.organization}',
        if (event.date.isNotEmpty) event.date,
        if (event.description.isNotEmpty) event.description,
      ].join('\n');
      if (entry.isEmpty) continue;
      switch (event.kind.toLowerCase()) {
        case 'work':
          experience.add(entry);
        case 'education':
          education.add(entry);
      }
    }

    final categories = readMap(about['skill_categories']);
    final seen = <String>{};
    final skills = <String>[];
    for (final value in categories.values) {
      for (final skill in readStrings(value)) {
        final trimmed = skill.trim();
        if (trimmed.isNotEmpty && seen.add(trimmed.toLowerCase())) {
          skills.add(trimmed);
        }
      }
    }

    return ResumeContent(
      name: readString(about['name']),
      headline: headlineParts.join(' • '),
      profile: profile,
      experience: experience,
      education: education,
      skills: skills.join(', '),
    );
  }

  factory ResumeContent.fallback() => ResumeContent(
        name: String.fromEnvironment('PORTFOLIO_NAME',
            defaultValue: 'Ranjith V P'),
        headline: '',
        profile: '',
        experience: const [],
        education: const [],
        skills: '',
      );
}
