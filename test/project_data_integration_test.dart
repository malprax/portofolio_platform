import 'package:flutter_test/flutter_test.dart';
import 'package:portofolio_platform/app/core/services/project_asset_service.dart';
import 'package:portofolio_platform/app/data/providers/project_provider.dart';
import 'package:portofolio_platform/app/data/models/project_model.dart';
import 'package:portofolio_platform/app/data/repositories/project_repository.dart';
import 'package:portofolio_platform/app/modules/home/controllers/home_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late ProjectRepository repository;

  setUp(() {
    repository = ProjectRepository(provider: ProjectProvider());
  });

  test('repository loads exactly five indexed projects', () async {
    final projects = await repository.getProjects();

    expect(projects, hasLength(5));
    expect(projects.map((project) => project.slug).toSet(), {
      'kavela',
      'haramain-platform',
      'retail-pos-system',
      'swarm-drone-research',
      'veripalm-carbon',
    });
  });

  test('featured and current-work selection come from project data', () async {
    final projects = await repository.getProjects();
    final controller = HomeController(repository: repository);
    controller.projects.value = projects;

    expect(controller.featuredProjects, hasLength(4));
    expect(
      controller.featuredProjects.every((project) => project.featured),
      isTrue,
    );
    expect(controller.currentWorkProjects, hasLength(3));
    expect(
      controller.currentWorkProjects,
      controller.featuredProjects.take(3).toList(),
    );
  });

  test(
    'embedded asset metadata resolves thumbnail, hero, and gallery',
    () async {
      final projects = await repository.getProjects();

      for (final project in projects) {
        expect(
          ProjectAssetService.thumbnail(project),
          'assets/projects/${project.slug}/thumbnail.webp',
        );
        expect(
          ProjectAssetService.hero(project),
          'assets/projects/${project.slug}/hero.webp',
        );
        expect(ProjectAssetService.gallery(project), hasLength(3));
        expect(
          ProjectAssetService.architecture(project),
          'assets/projects/${project.slug}/architecture.webp',
        );
      }
    },
  );

  test('missing embedded assets resolve to explicit fallbacks', () {
    const project = ProjectModel(
      id: 'missing-assets',
      slug: 'missing-assets',
      title: 'Missing Assets',
      subtitle: '',
      shortDescription: '',
      description: '',
      category: '',
      status: '',
      year: 2026,
      problem: '',
      solution: '',
      result: '',
      architectureDescription: '',
    );

    expect(ProjectAssetService.thumbnail(project), isEmpty);
    expect(ProjectAssetService.hero(project), isEmpty);
    expect(ProjectAssetService.gallery(project), isEmpty);
    expect(ProjectAssetService.architecture(project), isEmpty);
  });
}
