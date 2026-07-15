import 'dart:convert';

import 'package:flutter/services.dart';

class AcademicContentProvider {
  static const _basePath = 'assets/data/academic';

  Future<Map<String, dynamic>> loadObject(String fileName) async {
    final decoded = await _decode(fileName);
    if (decoded is! Map) {
      throw FormatException('$fileName must contain a JSON object.');
    }
    return Map<String, dynamic>.from(decoded);
  }

  Future<List<Map<String, dynamic>>> loadList(String fileName) async {
    final decoded = await _decode(fileName);
    if (decoded is! List) {
      throw FormatException('$fileName must contain a JSON array.');
    }
    return decoded
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList(growable: false);
  }

  Future<dynamic> _decode(String fileName) async {
    try {
      return jsonDecode(await rootBundle.loadString('$_basePath/$fileName'));
    } on FormatException catch (error) {
      throw FormatException(
        'Invalid academic JSON in $fileName: ${error.message}',
      );
    } catch (error) {
      throw StateError('Unable to load academic content $fileName: $error');
    }
  }
}
