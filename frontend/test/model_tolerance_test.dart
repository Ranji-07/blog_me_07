import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio/models/about_profile.dart';
import 'package:portfolio/models/journey_content.dart';
import 'package:portfolio/models/json_read.dart';
import 'package:portfolio/models/project.dart';
import 'package:portfolio/models/resume_content.dart';
import 'package:portfolio/screens/widgets/landing/landing_content.dart';

/// Hand-edited content can carry the wrong JSON type; the models must read
/// it without throwing so one typo never takes a section down.
void main() {
  group('json readers', () {
    test('coerce scalars and fall back on other types', () {
      expect(readString(2024), '2024');
      expect(readString(true), 'true');
      expect(readString({'a': 1}, 'fallback'), 'fallback');
      expect(readString(null), '');
      expect(readBool('true'), isTrue);
      expect(readBool('TRUE '), isTrue);
      expect(readBool('yes'), isFalse);
      expect(readBool(1), isFalse);
      expect(readInt('7'), 7);
      expect(readInt(7.9), 7);
      expect(readInt('x'), isNull);
      expect(readDouble('18.5'), 18.5);
      expect(readStrings(['a', 2, null, {}]), ['a', '2']);
      expect(readStrings('a'), isEmpty);
      expect(readMap([1]), isEmpty);
      expect(
          readMaps([
            {'a': 1},
            3
          ]),
          [
            {'a': 1}
          ]);
    });
  });

  group('JourneyEvent', () {
    test('accepts a string "current" and a numeric date', () {
      final event = JourneyEvent.fromJson({
        'title': 'Engineer',
        'current': 'true',
        'date': 2024,
        'technologies': ['Dart', 3],
      });
      expect(event.isCurrent, isTrue);
      expect(event.date, '2024');
      expect(event.year, '2024');
      expect(event.technologies, ['Dart', '3']);
      expect(event.label, 'Engineer');
    });

    test('missing fields use defaults', () {
      final event = JourneyEvent.fromJson(const {});
      expect(event.kind, 'Work');
      expect(event.title, isEmpty);
      expect(event.isCurrent, isFalse);
      expect(event.technologies, isEmpty);
    });

    test('content skips non-object events and wrong-type lists', () {
      final content = JourneyContent.fromJson({
        'title': 5,
        'events': [
          'not an event',
          {'title': 'A', 'date': '2020'},
        ],
      });
      expect(content.title, '5');
      expect(content.events.single.title, 'A');
      expect(JourneyContent.fromJson({'events': 'oops'}).events, isEmpty);
    });
  });

  test('AboutProfile tolerates wrong-type fields', () {
    final profile = AboutProfile.fromJson({
      'about_me': 'not a list',
      'skill_categories': {
        'Cloud': ['AWS', 1],
        'Bad': 'x',
      },
    });
    expect(profile.aboutMe, isEmpty);
    expect(profile.skillCategories['Cloud'], ['AWS', '1']);
    expect(profile.skillCategories['Bad'], isEmpty);
    expect(
        AboutProfile.fromJson({
          'skill_categories': 'x',
          'skills': {
            'Lang': ['Dart']
          },
        }).skillCategories,
        {
          'Lang': ['Dart']
        });
  });

  test('Project tolerates a string id and wrong-type fields', () {
    final project = Project.fromJson({
      'id': '12',
      'title': 'Deck',
      'stack': ['Flutter'],
      'sections': [
        {'label': 'Why', 'text': 3},
        'bad',
      ],
      'links': 'none',
      'screenshot': 42,
    });
    expect(project.id, 12);
    expect(project.sections.single.text, '3');
    expect(project.links, isEmpty);
    expect(project.screenshot, '42');
    expect(Project.fromJson(const {}).title, isEmpty);
  });

  test('LandingContent tolerates numeric strings and missing sections', () {
    final content = LandingContent.fromJson({
      'about': {
        'name': 'R',
        'roles': ['SDE', 7],
        'name_font_weight': '700',
        'name_font_size': '20',
      },
      'contact': 'missing',
    });
    expect(content.roles, ['SDE', '7']);
    expect(content.nameFontWeight, 700);
    expect(content.nameFontSize, 20);
    expect(content.email, isEmpty);
    expect(LandingContent.fromJson(const {}).name, 'Portfolio');
  });

  test('ResumeContent reads a string "current" flag', () {
    final resume = ResumeContent.fromPortfolio({
      'about': {'name': 'R'},
      'journey': {
        'events': [
          {'type': 'Work', 'title': 'SDE', 'current': 'true', 'date': 2024},
        ],
      },
    });
    expect(resume.headline, 'SDE');
    expect(resume.experience.single, contains('2024'));
  });
}
