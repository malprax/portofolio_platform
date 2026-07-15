int parseInt(dynamic value) =>
    value is int ? value : int.tryParse('$value') ?? 0;

String parseString(dynamic value) => value?.toString().trim() ?? '';

bool parseBool(dynamic value) => value == true;

List<String> parseStringList(dynamic value) => value is List
    ? value
          .map(parseString)
          .where((item) => item.isNotEmpty)
          .toList(growable: false)
    : const [];
