import '../../data/models/project_model.dart';

class ProjectAssetService {
  ProjectAssetService._();

  static const String _projectRoot = 'assets/projects';

  static String projectDirectory(ProjectModel project) {
    return '$_projectRoot/${project.slug}';
  }

  static String thumbnail(ProjectModel project) {
    final filename = project.assets.thumbnail.trim();

    if (filename.isNotEmpty) {
      return _resolveProjectAsset(project: project, filename: filename);
    }

    return '';
  }

  static String hero(ProjectModel project) {
    final filename = project.assets.hero.trim();

    if (filename.isNotEmpty) {
      return _resolveProjectAsset(project: project, filename: filename);
    }

    return thumbnail(project);
  }

  static String architecture(ProjectModel project) {
    final filename = project.assets.architecture.trim();

    if (filename.isNotEmpty) {
      return _resolveProjectAsset(project: project, filename: filename);
    }

    return '';
  }

  static List<String> gallery(ProjectModel project) {
    return project.assets.gallery
        .map((filename) => filename.trim())
        .where((filename) => filename.isNotEmpty)
        .map(
          (filename) =>
              _resolveProjectAsset(project: project, filename: filename),
        )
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
