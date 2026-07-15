import '../../data/models/project_model.dart';

class ProjectCatalogService {
  ProjectCatalogService._();

  static List<String> categories(List<ProjectModel> projects) {
    final categories =
        projects
            .map((project) => project.category.trim())
            .where((category) => category.isNotEmpty)
            .toSet()
            .toList()
          ..sort();

    return ['All', ...categories];
  }

  static List<ProjectModel> filter({
    required List<ProjectModel> projects,
    String query = '',
    String category = 'All',
  }) {
    final normalizedQuery = _normalize(query);

    return projects
        .where((project) {
          final matchesCategory =
              category == 'All' || project.category.trim() == category;

          if (!matchesCategory || normalizedQuery.isEmpty) {
            return matchesCategory;
          }

          final searchableValues = [
            project.title,
            project.subtitle,
            project.shortDescription,
            project.description,
            project.category,
            project.status,
            ...project.technologies,
            ...project.platforms,
            ...project.features,
          ];

          return searchableValues.any(
            (value) => _normalize(value).contains(normalizedQuery),
          );
        })
        .toList(growable: false);
  }

  static List<ProjectModel> related({
    required ProjectModel currentProject,
    required List<ProjectModel> projects,
    int limit = 3,
  }) {
    final candidates =
        projects
            .where((project) => project.slug != currentProject.slug)
            .map(
              (project) => _ScoredProject(
                project: project,
                score: relatedScore(currentProject, project),
              ),
            )
            .toList()
          ..sort((first, second) {
            final scoreComparison = second.score.compareTo(first.score);
            if (scoreComparison != 0) return scoreComparison;

            final yearComparison = second.project.year.compareTo(
              first.project.year,
            );
            if (yearComparison != 0) return yearComparison;

            return first.project.title.compareTo(second.project.title);
          });

    return candidates
        .take(limit)
        .map((candidate) => candidate.project)
        .toList(growable: false);
  }

  static int relatedScore(ProjectModel current, ProjectModel candidate) {
    var score = 0;

    if (_normalize(candidate.category) == _normalize(current.category)) {
      score += 5;
    }

    final currentTechnologies = current.technologies.map(_normalize).toSet();
    final candidateTechnologies = candidate.technologies
        .map(_normalize)
        .toSet();
    score += currentTechnologies.intersection(candidateTechnologies).length * 3;

    if (_normalize(candidate.status) == _normalize(current.status)) score += 1;
    if ((candidate.year - current.year).abs() <= 1) score += 1;

    return score;
  }

  static String _normalize(String value) => value.trim().toLowerCase();
}

class _ScoredProject {
  final ProjectModel project;
  final int score;

  const _ScoredProject({required this.project, required this.score});
}
