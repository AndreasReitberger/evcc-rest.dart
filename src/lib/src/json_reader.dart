/// Lenient readers for evcc JSON.
///
/// The evcc state mirrors the internal UI state and has no compatibility
/// promise. A value with an unexpected type is read as `null` instead of
/// failing the whole response.
extension type const JsonReader(Map<String, dynamic> json) {
  /// A number as `double`, `null` if missing or not a number.
  double? number(String key) => switch (json[key]) {
    final num value => value.toDouble(),
    _ => null,
  };

  /// A whole number, `null` if missing or not a number.
  int? integer(String key) => switch (json[key]) {
    final num value => value.toInt(),
    _ => null,
  };

  /// A boolean, `null` if missing or not a boolean.
  bool? boolean(String key) => switch (json[key]) {
    final bool value => value,
    _ => null,
  };

  /// A string, `null` if missing, empty or not a string.
  String? string(String key) => switch (json[key]) {
    final String value when value.isNotEmpty => value,
    _ => null,
  };

  /// A date-time string, `null` if missing or invalid. evcc sends the zero
  /// time `0001-01-01T00:00:00Z` for "not set", which is read as `null`.
  DateTime? dateTime(String key) {
    final value = string(key);
    if (value == null) return null;
    final parsed = DateTime.tryParse(value);
    if (parsed == null || parsed.year <= 1) return null;
    return parsed;
  }

  /// A nested object, `null` if missing or not an object.
  JsonReader? object(String key) => switch (json[key]) {
    final Map<String, dynamic> value => JsonReader(value),
    _ => null,
  };

  /// The objects of a list; other entries are skipped. Empty if missing.
  List<JsonReader> objects(String key) => switch (json[key]) {
    final List<dynamic> list => [
      for (final item in list)
        if (item is Map<String, dynamic>) JsonReader(item),
    ],
    _ => const [],
  };

  /// The object values of a map with their keys. Empty if missing.
  Map<String, JsonReader> objectMap(String key) => switch (json[key]) {
    final Map<String, dynamic> map => {
      for (final MapEntry(:key, :value) in map.entries)
        if (value is Map<String, dynamic>) key: JsonReader(value),
    },
    _ => const {},
  };
}
