import 'dart:convert';

import 'package:flutter/services.dart';

class ProjectProvider {
  static const String _projectIndexAssetPath =
      'assets/data/projects/index.json';

  Future<List<Map<String, dynamic>>> fetchProjects() async {
    // Simulates the asynchronous behavior of a future backend request.
    await Future<void>.delayed(const Duration(milliseconds: 300));

    final projectPaths = await _loadProjectPaths();

    final projects = await Future.wait(projectPaths.map(_loadProject));

    return projects;
  }

  Future<List<String>> _loadProjectPaths() async {
    final rawIndex = await rootBundle.loadString(_projectIndexAssetPath);

    final decodedIndex = jsonDecode(rawIndex);

    if (decodedIndex is! Map) {
      throw const FormatException('Project index must contain a JSON object.');
    }

    final index = Map<String, dynamic>.from(decodedIndex);
    final rawProjects = index['projects'];

    if (rawProjects is! List) {
      throw const FormatException(
        'Project index must contain a projects array.',
      );
    }

    final paths = rawProjects
        .map<String>((item) {
          if (item is! Map) {
            throw const FormatException(
              'Every project index item must be a JSON object.',
            );
          }

          final entry = Map<String, dynamic>.from(item);
          final path = entry['path']?.toString().trim() ?? '';

          if (path.isEmpty) {
            throw const FormatException(
              'Every project index item must contain a path.',
            );
          }

          return path;
        })
        .toList(growable: false);

    if (paths.toSet().length != paths.length) {
      throw const FormatException('Project index contains duplicate paths.');
    }

    return paths;
  }

  Future<Map<String, dynamic>> _loadProject(String assetPath) async {
    final rawProject = await rootBundle.loadString(assetPath);

    final decodedProject = jsonDecode(rawProject);

    if (decodedProject is! Map) {
      throw FormatException(
        'Project file must contain a JSON object: $assetPath',
      );
    }

    return Map<String, dynamic>.from(decodedProject);
  }
}
