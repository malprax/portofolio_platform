import 'dart:convert';

import 'package:flutter/services.dart';

import '../../data/models/project_model.dart';

class ProjectAssetService {
  ProjectAssetService._();

  static const String _projectRoot = 'assets/projects';

  static String projectDirectory(ProjectModel project) {
    return '$_projectRoot/${project.slug}';
  }

  static String assetMetadataPath(ProjectModel project) {
    return '${projectDirectory(project)}/project_assets.json';
  }

  static Future<ProjectAssets> loadAssets(ProjectModel project) async {
    final metadataPath = assetMetadataPath(project);

    try {
      final rawJson = await rootBundle.loadString(metadataPath);
      final decodedJson = jsonDecode(rawJson);

      if (decodedJson is! Map) {
        return project.assets;
      }

      return ProjectAssets.fromJson(Map<String, dynamic>.from(decodedJson));
    } catch (_) {
      return project.assets;
    }
  }

  static String thumbnail(ProjectModel project, {ProjectAssets? assets}) {
    final source = assets ?? project.assets;
    final filename = source.thumbnail.trim();

    if (filename.isNotEmpty) {
      return _resolveProjectAsset(project: project, filename: filename);
    }

    final legacyPath = project.thumbnail.trim();

    if (legacyPath.isNotEmpty) {
      return legacyPath;
    }

    return '';
  }

  static String hero(ProjectModel project, {ProjectAssets? assets}) {
    final source = assets ?? project.assets;
    final filename = source.hero.trim();

    if (filename.isNotEmpty) {
      return _resolveProjectAsset(project: project, filename: filename);
    }

    return thumbnail(project, assets: source);
  }

  static String architecture(ProjectModel project, {ProjectAssets? assets}) {
    final source = assets ?? project.assets;
    final filename = source.architecture.trim();

    if (filename.isNotEmpty) {
      return _resolveProjectAsset(project: project, filename: filename);
    }

    final legacyPath = project.architectureImage?.trim() ?? '';

    if (legacyPath.isNotEmpty) {
      return legacyPath;
    }

    return '';
  }

  static List<String> gallery(ProjectModel project, {ProjectAssets? assets}) {
    final source = assets ?? project.assets;

    final metadataGallery = source.gallery
        .map((filename) => filename.trim())
        .where((filename) => filename.isNotEmpty)
        .map(
          (filename) =>
              _resolveProjectAsset(project: project, filename: filename),
        )
        .toList(growable: false);

    if (metadataGallery.isNotEmpty) {
      return metadataGallery;
    }

    return project.gallery
        .map((path) => path.trim())
        .where((path) => path.isNotEmpty)
        .toList(growable: false);
  }

  static String _resolveProjectAsset({
    required ProjectModel project,
    required String filename,
  }) {
    final normalizedFilename = filename.trim();

    if (normalizedFilename.isEmpty) {
      return '';
    }

    if (_isExternalUrl(normalizedFilename)) {
      return normalizedFilename;
    }

    if (normalizedFilename.startsWith('assets/')) {
      return normalizedFilename;
    }

    return '${projectDirectory(project)}/$normalizedFilename';
  }

  static bool _isExternalUrl(String value) {
    final uri = Uri.tryParse(value);

    return uri != null && (uri.scheme == 'http' || uri.scheme == 'https');
  }
}
