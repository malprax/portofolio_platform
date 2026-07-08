class ProjectModel {
  final String id;
  final String title;
  final String slug;
  final String subtitle;
  final String description;
  final String technology;
  final List<String> gallery;
  final String? githubUrl;
  final String? demoUrl;
  final bool featured;

  const ProjectModel({
    required this.id,
    required this.title,
    required this.slug,
    required this.subtitle,
    required this.description,
    required this.technology,
    this.gallery = const [],
    this.githubUrl,
    this.demoUrl,
    this.featured = false,
  });

  factory ProjectModel.fromJson(Map<String, dynamic> json) {
    return ProjectModel(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      slug: json['slug']?.toString() ?? '',
      subtitle: json['subtitle']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      technology: json['technology']?.toString() ?? '',
      gallery: List<String>.from(json['gallery'] ?? []),
      githubUrl: json['githubUrl']?.toString(),
      demoUrl: json['demoUrl']?.toString(),
      featured: json['featured'] == true,
    );
  }
}
