import '../models/project_model.dart';
import '../providers/project_provider.dart';

class ProjectRepository {
  final ProjectProvider provider;

  ProjectRepository({required this.provider});

  Future<List<ProjectModel>> getProjects() async {
    final records = await provider.fetchProjects();

    return records.map(ProjectModel.fromJson).toList();
  }
}
