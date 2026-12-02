/// Tolerant readers for values decoded from `portfolio.json`.
///
/// Content is hand-edited, so a field can arrive with the wrong JSON type
/// (`"current": "true"`, `"date": 2024`). These readers coerce what they
/// sensibly can and fall back otherwise, so one typo never fails a section.
library;

/// A string for strings, numbers and booleans; [fallback] for anything else.
String readString(Object? value, [String fallback = '']) =>
    readOptionalString(value) ?? fallback;

/// Like [readString] but keeps "absent" distinguishable from empty.
String? readOptionalString(Object? value) => switch (value) {
      final String text => text,
      final num number => number.toString(),
      final bool flag => flag.toString(),
      _ => null,
    };

/// `true` for the boolean `true` and the string "true" (any case).
bool readBool(Object? value) =>
    value == true || (value is String && value.trim().toLowerCase() == 'true');

int? readInt(Object? value) => switch (value) {
      final int number => number,
      final num number => number.toInt(),
      final String text =>
        int.tryParse(text.trim()) ?? double.tryParse(text.trim())?.toInt(),
      _ => null,
    };

double? readDouble(Object? value) => switch (value) {
      final num number => number.toDouble(),
      final String text => double.tryParse(text.trim()),
      _ => null,
    };

/// The string-like items of a list; non-lists read as empty.
List<String> readStrings(Object? value) => value is List
    ? value.map(readOptionalString).whereType<String>().toList()
    : const [];

/// A JSON object with string keys; anything else reads as empty.
Map<String, dynamic> readMap(Object? value) => value is Map
    ? value.map((key, item) => MapEntry(key.toString(), item))
    : const {};

/// The JSON objects inside a list; other items and non-lists are skipped.
List<Map<String, dynamic>> readMaps(Object? value) =>
    value is List ? value.whereType<Map>().map(readMap).toList() : const [];
