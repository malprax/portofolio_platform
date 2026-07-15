class ProjectAssets {
  final String thumbnail;
  final String hero;
  final String architecture;
  final List<String> gallery;

  const ProjectAssets({
    this.thumbnail = '',
    this.hero = '',
    this.architecture = '',
    this.gallery = const [],
  });

  factory ProjectAssets.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return const ProjectAssets();
    }

    return ProjectAssets(
      thumbnail: json['thumbnail']?.toString().trim() ?? '',
      hero: json['hero']?.toString().trim() ?? '',
      architecture: json['architecture']?.toString().trim() ?? '',
      gallery: _parseStringList(json['gallery']),
    );
  }

  static List<String> _parseStringList(dynamic value) {
    if (value is! List) {
      return const [];
    }

    return value
        .map((item) => item?.toString().trim() ?? '')
        .where((item) => item.isNotEmpty)
        .toList(growable: false);
  }
}

class ProjectModel {
  final String id;
  final String slug;
  final String title;
  final String subtitle;
  final String shortDescription;
  final String description;

  final String category;
  final String type;
  final String client;
  final String status;
  final int year;

  final List<String> technologies;
  final List<String> platforms;
  final List<String> features;

  final String problem;
  final String solution;
  final String result;

  final List<String> myRole;
  final List<String> challenges;
  final List<String> lessonsLearned;

  final String architectureDescription;

  final List<ProjectTimelineItem> timeline;
  final ProjectStatistics statistics;

  final String? githubUrl;
  final String? demoUrl;

  final bool featured;
  final ProjectAssets assets;

  const ProjectModel({
    required this.id,
    required this.slug,
    required this.title,
    required this.subtitle,
    required this.shortDescription,
    required this.description,
    required this.category,
    this.type = '',
    this.client = '',
    required this.status,
    required this.year,
    this.technologies = const [],
    this.platforms = const [],
    this.features = const [],
    required this.problem,
    required this.solution,
    required this.result,
    this.myRole = const [],
    this.challenges = const [],
    this.lessonsLearned = const [],
    required this.architectureDescription,
    this.timeline = const [],
    this.statistics = const ProjectStatistics(),
    this.githubUrl,
    this.demoUrl,
    this.featured = false,
    this.assets = const ProjectAssets(),
  });

  factory ProjectModel.fromJson(Map<String, dynamic> json) {
    return ProjectModel(
      id: json['id']?.toString().trim() ?? '',
      slug: json['slug']?.toString().trim() ?? '',
      title: json['title']?.toString().trim() ?? '',
      subtitle: json['subtitle']?.toString().trim() ?? '',
      shortDescription: json['shortDescription']?.toString().trim() ?? '',
      description: json['description']?.toString().trim() ?? '',
      category: json['category']?.toString().trim() ?? '',
      type: json['type']?.toString().trim() ?? '',
      client: json['client']?.toString().trim() ?? '',
      status: json['status']?.toString().trim() ?? '',
      year: _parseInt(json['year']),
      technologies: _parseStringList(json['technologies']),
      platforms: _parseStringList(json['platforms']),
      features: _parseStringList(json['features']),
      problem: json['problem']?.toString().trim() ?? '',
      solution: json['solution']?.toString().trim() ?? '',
      result: json['result']?.toString().trim() ?? '',
      myRole: _parseStringList(json['myRole']),
      challenges: _parseStringList(json['challenges']),
      lessonsLearned: _parseStringList(json['lessonsLearned']),
      architectureDescription:
          json['architectureDescription']?.toString().trim() ?? '',
      timeline: _parseTimeline(json['timeline']),
      statistics: ProjectStatistics.fromJson(_parseMap(json['statistics'])),
      githubUrl: _parseNullableString(json['githubUrl']),
      demoUrl: _parseNullableString(json['demoUrl']),
      featured: json['featured'] == true,
      assets: ProjectAssets.fromJson(_parseNullableMap(json['assets'])),
    );
  }

  bool get hasExperienceContent {
    return myRole.isNotEmpty ||
        challenges.isNotEmpty ||
        lessonsLearned.isNotEmpty;
  }

  bool get hasExternalLinks {
    return githubUrl != null || demoUrl != null;
  }

  static int _parseInt(dynamic value) {
    if (value is int) {
      return value;
    }

    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  static String? _parseNullableString(dynamic value) {
    final parsedValue = value?.toString().trim();

    if (parsedValue == null || parsedValue.isEmpty) {
      return null;
    }

    return parsedValue;
  }

  static List<String> _parseStringList(dynamic value) {
    if (value is! List) {
      return const [];
    }

    return value
        .map((item) => item?.toString().trim() ?? '')
        .where((item) => item.isNotEmpty)
        .toList(growable: false);
  }

  static Map<String, dynamic> _parseMap(dynamic value) {
    if (value is Map<String, dynamic>) {
      return value;
    }

    if (value is Map) {
      return Map<String, dynamic>.from(value);
    }

    return const {};
  }

  static Map<String, dynamic>? _parseNullableMap(dynamic value) {
    if (value is Map<String, dynamic>) {
      return value;
    }

    if (value is Map) {
      return Map<String, dynamic>.from(value);
    }

    return null;
  }

  static List<ProjectTimelineItem> _parseTimeline(dynamic value) {
    if (value is! List) {
      return const [];
    }

    return value
        .whereType<Map>()
        .map(
          (item) =>
              ProjectTimelineItem.fromJson(Map<String, dynamic>.from(item)),
        )
        .toList(growable: false);
  }
}

class ProjectTimelineItem {
  final String period;
  final String title;
  final String description;

  const ProjectTimelineItem({
    required this.period,
    required this.title,
    required this.description,
  });

  factory ProjectTimelineItem.fromJson(Map<String, dynamic> json) {
    return ProjectTimelineItem(
      period: json['period']?.toString().trim() ?? '',
      title: json['title']?.toString().trim() ?? '',
      description: json['description']?.toString().trim() ?? '',
    );
  }
}

class ProjectStatistics {
  final String duration;
  final String version;
  final int modules;
  final int screens;
  final int linesOfCode;
  final int contributors;

  const ProjectStatistics({
    this.duration = '',
    this.version = '',
    this.modules = 0,
    this.screens = 0,
    this.linesOfCode = 0,
    this.contributors = 0,
  });

  factory ProjectStatistics.fromJson(Map<String, dynamic> json) {
    return ProjectStatistics(
      duration: json['duration']?.toString().trim() ?? '',
      version: json['version']?.toString().trim() ?? '',
      modules: _parseInt(json['modules']),
      screens: _parseInt(json['screens']),
      linesOfCode: _parseInt(json['linesOfCode']),
      contributors: _parseInt(json['contributors']),
    );
  }

  static int _parseInt(dynamic value) {
    if (value is int) {
      return value;
    }

    return int.tryParse(value?.toString() ?? '') ?? 0;
  }
}
