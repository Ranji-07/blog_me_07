import 'package:portfolio/models/json_read.dart';

/// Hero copy and links read from the `about` and `contact` config keys.
class LandingContent {
  final String name;
  final String title;
  final List<String> roles;
  final String availability;
  final String? nameFontFamily;
  final double? nameFontSize;
  final int? nameFontWeight;
  final double? roleFontSize;
  final String avatarUrl;
  final String portraitUrl;
  final String heroBackgroundUrl;
  final String heroBackgroundAsset;
  final String valueStatement;
  final String email;
  final String githubUrl;
  final String linkedinUrl;

  const LandingContent({
    required this.name,
    required this.title,
    required this.roles,
    required this.availability,
    required this.nameFontFamily,
    required this.nameFontSize,
    required this.nameFontWeight,
    required this.roleFontSize,
    required this.avatarUrl,
    required this.portraitUrl,
    required this.heroBackgroundUrl,
    required this.heroBackgroundAsset,
    required this.valueStatement,
    required this.email,
    required this.githubUrl,
    required this.linkedinUrl,
  });

  List<String> get displayRoles => roles.isNotEmpty
      ? roles
      : title.trim().isEmpty
          ? const []
          : [title];

  factory LandingContent.fromJson(Map<String, dynamic> json) {
    final about = readMap(json['about']);
    final contact = readMap(json['contact']);
    final social = readMap(contact['social']);
    final roles = readStrings(about['roles'])
        .where((role) => role.trim().isNotEmpty)
        .toList();
    return LandingContent(
      name: readString(about['name'], 'Portfolio'),
      title: readString(about['title']),
      roles: roles,
      availability: readString(about['availability'], 'open'),
      nameFontFamily: readOptionalString(about['name_font_family']),
      nameFontSize: readDouble(about['name_font_size']),
      nameFontWeight: readInt(about['name_font_weight']),
      roleFontSize: readDouble(about['role_font_size']),
      avatarUrl: readString(about['avatar_url']),
      portraitUrl: readString(about['portrait_url']),
      heroBackgroundUrl: readOptionalString(about['hero_background_url']) ??
          readString(about['portrait_url']),
      heroBackgroundAsset: readString(about['hero_background_asset']),
      valueStatement: readString(about['value_statement']),
      email: readString(contact['email']),
      githubUrl: readString(social['github']),
      linkedinUrl: readString(social['linkedin']),
    );
  }
}
