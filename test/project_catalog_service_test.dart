import 'package:flutter_test/flutter_test.dart';
import 'package:portofolio_platform/app/core/services/project_catalog_service.dart';
import 'package:portofolio_platform/app/data/models/project_model.dart';

void main() {
  group('ProjectCatalogService', () {
    final target = _project(
      slug: 'target',
      title: 'Title Needle',
      subtitle: 'Subtitle Marker',
      shortDescription: 'Short Summary Token',
      description: 'Detailed Narrative Phrase',
      category: 'Category Signal',
      status: 'Status Beacon',
      technologies: const ['Technology Key'],
      platforms: const ['Platform Match'],
      features: const ['Feature Finder'],
    );
    final unrelated = _project(slug: 'unrelated', title: 'Something Else');
    final projects = [target, unrelated];

    const queries = {
      'title': 'title needle',
      'subtitle': 'subtitle marker',
      'shortDescription': 'summary token',
      'description': 'narrative phrase',
      'category': 'category signal',
      'status': 'status beacon',
      'technologies': 'technology key',
      'platforms': 'platform match',
      'features': 'feature finder',
    };

    for (final entry in queries.entries) {
      test('searches ${entry.key}', () {
        final result = ProjectCatalogService.filter(
          projects: projects,
          query: entry.value,
        );

        expect(result, [target]);
      });
    }

    test('builds sorted unique categories from project data', () {
      final result = ProjectCatalogService.categories([
        _project(slug: 'b', category: 'Travel'),
        _project(slug: 'a', category: 'AI'),
        _project(slug: 'duplicate', category: 'Travel'),
        _project(slug: 'empty', category: ' '),
      ]);

      expect(result, ['All', 'AI', 'Travel']);
    });

    test('combines category and query filters', () {
      final result = ProjectCatalogService.filter(
        projects: projects,
        query: 'title',
        category: 'Category Signal',
      );

      expect(result, [target]);
    });

    test('related projects exclude current and rank strongest match first', () {
      final current = _project(
        slug: 'current',
        category: 'Robotics',
        status: 'Research',
        year: 2026,
        technologies: const ['Flutter', 'Simulation'],
      );
      final strongest = _project(
        slug: 'strongest',
        category: 'Robotics',
        status: 'Research',
        year: 2026,
        technologies: const ['Flutter', 'Simulation'],
      );
      final weaker = _project(
        slug: 'weaker',
        category: 'Retail',
        year: 2020,
        technologies: const ['Flutter'],
      );

      final result = ProjectCatalogService.related(
        currentProject: current,
        projects: [weaker, current, strongest],
      );

      expect(result, [strongest, weaker]);
      expect(result, isNot(contains(current)));
    });
  });
}

ProjectModel _project({
  required String slug,
  String title = 'Project',
  String subtitle = '',
  String shortDescription = '',
  String description = '',
  String category = '',
  String status = '',
  int year = 2025,
  List<String> technologies = const [],
  List<String> platforms = const [],
  List<String> features = const [],
}) {
  return ProjectModel(
    id: slug,
    slug: slug,
    title: title,
    subtitle: subtitle,
    shortDescription: shortDescription,
    description: description,
    category: category,
    status: status,
    year: year,
    technologies: technologies,
    platforms: platforms,
    features: features,
    problem: '',
    solution: '',
    result: '',
    architectureDescription: '',
  );
}
