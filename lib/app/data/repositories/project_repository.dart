import '../models/project_model.dart';
import '../providers/project_provider.dart';

class ProjectRepository {
  final ProjectProvider provider;

  ProjectRepository({required this.provider});

  Future<List<ProjectModel>> getProjects() async {
    final records = await provider.fetchProjects();

    return records.map(ProjectModel.fromJson).toList();
  }

  Future<ProjectModel?> getProjectBySlug(String slug) async {
    final projects = await getProjects();

    try {
      return projects.firstWhere((project) => project.slug == slug);
    } catch (_) {
      return null;
    }
  }

  Future<List<ProjectModel>> getFeaturedProjects() async {
    final projects = await getProjects();

    return projects.where((project) => project.featured).toList();
  }
}
