/// Reads typed fields from a decoded JSON object and names the event and field in every
/// [FormatException], so a contract break is easy to find in logs.
class JsonObjectReader {
  JsonObjectReader(Object? value, this.context)
    : json = value is Map
          ? value.cast<String, Object?>()
          : throw FormatException('$context: expected a JSON object');

  final Map<String, Object?> json;
  final String context;

  T _read<T>(String key) {
    final value = json[key];
    if (value is T) return value;
    throw FormatException('$context: "$key" should be $T, got $value');
  }

  T? _readOptional<T>(String key) {
    final value = json[key];
    if (value == null || value is T) return value as T?;
    throw FormatException('$context: "$key" should be $T, got $value');
  }

  String readString(String key) => _read<String>(key);
  String? readOptionalString(String key) => _readOptional<String>(key);
  int readInt(String key) => _read<num>(key).toInt();
  int? readOptionalInt(String key) => _readOptional<num>(key)?.toInt();
  num readNumber(String key) => _read<num>(key);
  bool readBool(String key) => _read<bool>(key);
  bool? readOptionalBool(String key) => _readOptional<bool>(key);

  DateTime readTimestamp(String key) {
    final timestamp = DateTime.tryParse(readString(key));
    if (timestamp == null) {
      throw FormatException('$context: "$key" is not a timestamp');
    }
    return timestamp.toUtc();
  }

  DateTime? readOptionalTimestamp(String key) =>
      json[key] == null ? null : readTimestamp(key);

  JsonObjectReader readObject(String key) =>
      JsonObjectReader(json[key], '$context.$key');

  JsonObjectReader? readOptionalObject(String key) =>
      json[key] == null ? null : readObject(key);

  List<JsonObjectReader> readObjectList(String key) => [
    for (final (index, item) in _read<List<Object?>>(key).indexed)
      JsonObjectReader(item, '$context.$key[$index]'),
  ];

  List<String> readStringList(String key) =>
      _read<List<Object?>>(key).cast<String>();

  List<int> readIntList(String key) => [
    for (final value in _read<List<Object?>>(key).cast<num>()) value.toInt(),
  ];
}

Map<String, int> readIntMap(JsonObjectReader values) => {
  for (final key in values.json.keys)
    key.toString(): values.readInt(key.toString()),
};
