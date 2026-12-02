import 'json_read.dart';

class JourneyContent {
  final String title;
  final String subtitle;
  final List<JourneyEvent> events;

  const JourneyContent(
      {required this.title, required this.subtitle, required this.events});

  factory JourneyContent.fromJson(Map<String, dynamic> journey) {
    final events = readMaps(journey['events'])
        .map(JourneyEvent.fromJson)
        .toList()
      ..sort((a, b) => a.sortKey.compareTo(b.sortKey));
    return JourneyContent(
      title: readString(journey['title'], 'The Journey So Far'),
      subtitle: readString(journey['subtitle']),
      events: events,
    );
  }
}

class JourneyEvent {
  final String kind;
  final String year;
  final String title;
  final String label;
  final String organization;
  final String date;
  final String sortDate;
  final String description;
  final List<String> technologies;
  final List<String> highlights;
  final String link;
  final bool isCurrent;

  const JourneyEvent({
    required this.kind,
    required this.year,
    required this.title,
    required this.label,
    required this.organization,
    required this.date,
    required this.sortDate,
    required this.description,
    this.technologies = const [],
    this.highlights = const [],
    this.link = '',
    this.isCurrent = false,
  });

  factory JourneyEvent.fromJson(Map<String, dynamic> json) {
    final title = readString(json['title']);
    return JourneyEvent(
      kind: readString(json['type'], 'Work'),
      year: _yearFrom(json['date']),
      title: title,
      label: readString(json['timeline_label'], title),
      organization: readString(json['organization']),
      date: readString(json['date']),
      sortDate: readString(json['timeline_date']),
      description: readString(json['description']),
      technologies: readStrings(json['technologies']),
      highlights: readStrings(json['highlights']),
      link: readString(json['link']),
      isCurrent: readBool(json['current']),
    );
  }

  String get shortDate =>
      RegExp(r'^[A-Za-z]{3}\s+\d{4}|^\d{4}').firstMatch(date)?.group(0) ?? date;

  int get sortKey {
    final match = RegExp(r'^\d{4}-(\d{2})-(\d{2})').firstMatch(sortDate);
    if (match != null) {
      return int.tryParse(match.group(0)!.replaceAll('-', '')) ?? 0;
    }
    return (int.tryParse(_yearFrom(date)) ?? 0) * 10000;
  }

  static String _yearFrom(Object? value) =>
      RegExp(r'\d{4}').firstMatch(readString(value))?.group(0) ?? '';
}
