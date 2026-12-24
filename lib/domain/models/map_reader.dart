/// An enum whose values are stored in Firestore as fixed strings.
abstract interface class WireEnum {
  /// The exact string stored in the schema, for example `EQUIPMENT_DOWN`.
  String get wireValue;
}

/// Reads typed fields from a Firestore or bundled JSON map.
///
/// Every failure is a [FormatException], so the data layer can catch one type
/// and skip a bad document. The message names the field but never its value,
/// because values can be health information that must not reach the logs.
class MapReader {
  const MapReader(this._map, this._model);

  final Map<String, dynamic> _map;
  final String _model;

  String string(String key) => _required(key, stringOrNull(key));
  String? stringOrNull(String key) => _optional<String>(key);

  bool boolean(String key) => _required(key, _optional<bool>(key));

  // Numbers are read as `num` because a stored 50.0 can come back as the int 50.
  int integer(String key) => _required(key, integerOrNull(key));
  int? integerOrNull(String key) => _optional<num>(key)?.toInt();
  double decimal(String key) => _required(key, _optional<num>(key)).toDouble();

  DateTime date(String key) => _required(key, dateOrNull(key));

  /// Accepts a [DateTime], or an ISO 8601 string from bundled JSON.
  ///
  /// The data layer converts Firestore `Timestamp`s to [DateTime] first, which
  /// keeps the domain layer free of Firebase imports.
  DateTime? dateOrNull(String key) => switch (_map[key]) {
    null => null,
    final DateTime value => value,
    final String value => DateTime.tryParse(value) ?? _fail(key),
    _ => _fail(key),
  };

  /// An unknown value is an error, unless [orElse] says what to use instead.
  /// A missing value is always an error.
  T enumValue<T extends WireEnum>(String key, List<T> values, {T? orElse}) =>
      _parseEnum(key, string(key), values, orElse: orElse);

  List<String> stringList(String key) => _required(
    key,
    _optional<List<dynamic>>(key),
  ).map((item) => item is String ? item : _fail(key)).toList();

  List<Map<String, dynamic>> mapList(String key) => _required(
    key,
    _optional<List<dynamic>>(key),
  ).map((item) => _stringKeyed(key, item)).toList();

  Map<String, String> stringMap(String key) => _stringKeyed(
    key,
    _map[key],
  ).map((name, value) => MapEntry(name, value is String ? value : _fail(key)));

  Map<String, T> enumMap<T extends WireEnum>(String key, List<T> values) =>
      stringMap(
        key,
      ).map((name, value) => MapEntry(name, _parseEnum(key, value, values)));

  T _parseEnum<T extends WireEnum>(
    String key,
    String raw,
    List<T> values, {
    T? orElse,
  }) {
    for (final value in values) {
      if (value.wireValue == raw) return value;
    }
    return orElse ?? _fail(key);
  }

  Map<String, dynamic> _stringKeyed(String key, Object? value) {
    if (value is! Map) _fail(key);
    return value.map(
      (name, item) => MapEntry(name is String ? name : _fail(key), item),
    );
  }

  T? _optional<T extends Object>(String key) => switch (_map[key]) {
    null => null,
    final T value => value,
    _ => _fail(key),
  };

  T _required<T extends Object>(String key, T? value) => value ?? _fail(key);

  Never _fail(String key) =>
      throw FormatException('$_model: missing or invalid field "$key"');
}
