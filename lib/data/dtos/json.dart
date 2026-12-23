typedef Json = Map<String, dynamic>;

extension JsonReader on Json {
  List<T> readList<T>(String key, T Function(Json item) decode) => [
    for (final item in this[key] as List<dynamic>) decode(item as Json),
  ];

  T readEnum<T extends Enum>(String key, List<T> values) =>
      parseEnum(values, this[key]);
}

final _capital = RegExp('[A-Z]');

T parseEnum<T extends Enum>(List<T> values, Object? raw) => values.firstWhere(
  (value) => enumCode(value) == raw,
  orElse: () => throw FormatException('Unknown $T', raw),
);

String enumCode(Enum value) => value.name
    .replaceAllMapped(_capital, (match) => '_${match[0]}')
    .toUpperCase();
