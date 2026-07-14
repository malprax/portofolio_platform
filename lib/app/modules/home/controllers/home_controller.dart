import 'package:get/get.dart';

import '../../../data/models/project_model.dart';
import '../../../data/repositories/project_repository.dart';

class HomeController extends GetxController {
  final ProjectRepository _repository;

  HomeController({required ProjectRepository repository})
    : _repository = repository;

  final projects = <ProjectModel>[].obs;
  final isLoading = false.obs;
  final errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    loadProjects();
  }

  Future<void> loadProjects() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final result = await _repository.getProjects();

      projects.assignAll(result);
    } catch (_) {
      projects.clear();
      errorMessage.value = 'Failed to load portfolio projects.';
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> refreshProjects() async {
    await loadProjects();
  }

  List<ProjectModel> get featuredProjects {
    return projects.where((project) => project.featured).toList();
  }

  List<ProjectModel> get latestProjects {
    final result = projects.toList()
      ..sort((first, second) => second.year.compareTo(first.year));

    return result.take(6).toList();
  }

  List<ProjectModel> get researchProjects {
    return projects.where((project) {
      final category = project.category.toLowerCase();
      final technologies = project.technologies
          .map((technology) => technology.toLowerCase())
          .toList();

      return category.contains('research') ||
          category.contains('robotics') ||
          technologies.contains('research') ||
          technologies.contains('simulation');
    }).toList();
  }

  List<ProjectModel> get currentWorkProjects {
    final featured = featuredProjects;

    if (featured.isNotEmpty) {
      return featured.take(3).toList();
    }

    return latestProjects.take(3).toList();
  }

  ProjectModel? findProjectBySlug(String slug) {
    for (final project in projects) {
      if (project.slug == slug) {
        return project;
      }
    }

    return null;
  }
}
