import 'json_read.dart';

class AboutProfile {
  final List<String> aboutMe;
  final Map<String, List<String>> skillCategories;

  const AboutProfile({
    required this.aboutMe,
    required this.skillCategories,
  });

  factory AboutProfile.fromJson(Map<String, dynamic> json) {
    final rawCategories = json['skill_categories'] is Map
        ? readMap(json['skill_categories'])
        : readMap(json['skills']);
    return AboutProfile(
      aboutMe: readStrings(json['about_me']),
      skillCategories:
          rawCategories.map((key, value) => MapEntry(key, readStrings(value))),
    );
  }
}
