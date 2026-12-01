import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio/models/about_profile.dart';
import 'package:portfolio/models/journey_content.dart';
import 'package:portfolio/models/project.dart';
import 'package:portfolio/services/portfolio_api.dart';

/// Smoke tests for the bundled portfolio content. They fail when a content
/// edit breaks the JSON shape the sections parse, or when a referenced asset
/// stops being bundled.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('bundled config loads with every section the shell renders', () async {
    final all = await PortfolioApi.fetchAll();
    for (final section in ['about', 'projects', 'journey', 'contact']) {
      expect(all[section], isA<Map<String, dynamic>>(),
          reason: 'portfolio.json is missing "$section"');
    }
  });

  test('about, journey and projects parse through their models', () async {
    final all = await PortfolioApi.fetchAll();

    final profile =
        AboutProfile.fromJson(all['about'] as Map<String, dynamic>);
    expect(profile.aboutMe, isNotEmpty);
    expect(profile.skillCategories, isNotEmpty);

    final journey =
        JourneyContent.fromJson(all['journey'] as Map<String, dynamic>);
    expect(journey.events, isNotEmpty);
    for (final event in journey.events) {
      expect(event.title.trim(), isNotEmpty, reason: 'journey event title');
      expect(event.date.trim(), isNotEmpty, reason: '${event.title} date');
    }

    final projects = (all['projects']
        as Map<String, dynamic>)['projects'] as List<dynamic>;
    expect(projects, isNotEmpty);
    for (final raw in projects.whereType<Map<String, dynamic>>()) {
      final project = Project.fromJson(raw);
      expect(project.title.trim(), isNotEmpty, reason: 'project title');
    }
  });

  test('assets referenced by the config are bundled', () async {
    final about =
        (await PortfolioApi.fetchAll())['about'] as Map<String, dynamic>;
    final paths = [
      about['profile_image'],
      about['resume'],
      about['hero_background_asset'],
    ].whereType<String>().where((path) => path.trim().isNotEmpty);

    expect(paths, isNotEmpty);
    for (final path in paths) {
      await expectLater(rootBundle.load(path), completes,
          reason: '$path is referenced by portfolio.json but not bundled');
    }
  });
}
