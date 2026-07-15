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

  Map<String, dynamic> toJson() {
    return {
      'thumbnail': thumbnail,
      'hero': hero,
      'architecture': architecture,
      'gallery': gallery,
    };
  }

  ProjectAssets copyWith({
    String? thumbnail,
    String? hero,
    String? architecture,
    List<String>? gallery,
  }) {
    return ProjectAssets(
      thumbnail: thumbnail ?? this.thumbnail,
      hero: hero ?? this.hero,
      architecture: architecture ?? this.architecture,
      gallery: gallery ?? this.gallery,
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

  // Legacy fields retained temporarily during asset migration.
  final String thumbnail;
  final List<String> gallery;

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

  // Legacy field retained temporarily during asset migration.
  final String? architectureImage;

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
    this.thumbnail = '',
    this.gallery = const [],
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
    this.architectureImage,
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
      thumbnail: json['thumbnail']?.toString().trim() ?? '',
      gallery: _parseStringList(json['gallery']),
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
      architectureImage: _parseNullableString(json['architectureImage']),
      timeline: _parseTimeline(json['timeline']),
      statistics: ProjectStatistics.fromJson(_parseMap(json['statistics'])),
      githubUrl: _parseNullableString(json['githubUrl']),
      demoUrl: _parseNullableString(json['demoUrl']),
      featured: json['featured'] == true,
      assets: ProjectAssets.fromJson(_parseNullableMap(json['assets'])),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'slug': slug,
      'title': title,
      'subtitle': subtitle,
      'shortDescription': shortDescription,
      'description': description,
      'category': category,
      'type': type,
      'client': client,
      'status': status,
      'year': year,
      'thumbnail': thumbnail,
      'gallery': gallery,
      'technologies': technologies,
      'platforms': platforms,
      'features': features,
      'problem': problem,
      'solution': solution,
      'result': result,
      'myRole': myRole,
      'challenges': challenges,
      'lessonsLearned': lessonsLearned,
      'architectureDescription': architectureDescription,
      'architectureImage': architectureImage,
      'timeline': timeline.map((item) => item.toJson()).toList(),
      'statistics': statistics.toJson(),
      'githubUrl': githubUrl,
      'demoUrl': demoUrl,
      'featured': featured,
      'assets': assets.toJson(),
    };
  }

  ProjectModel copyWith({
    String? id,
    String? slug,
    String? title,
    String? subtitle,
    String? shortDescription,
    String? description,
    String? category,
    String? type,
    String? client,
    String? status,
    int? year,
    String? thumbnail,
    List<String>? gallery,
    List<String>? technologies,
    List<String>? platforms,
    List<String>? features,
    String? problem,
    String? solution,
    String? result,
    List<String>? myRole,
    List<String>? challenges,
    List<String>? lessonsLearned,
    String? architectureDescription,
    String? architectureImage,
    List<ProjectTimelineItem>? timeline,
    ProjectStatistics? statistics,
    String? githubUrl,
    String? demoUrl,
    bool? featured,
    ProjectAssets? assets,
  }) {
    return ProjectModel(
      id: id ?? this.id,
      slug: slug ?? this.slug,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      shortDescription: shortDescription ?? this.shortDescription,
      description: description ?? this.description,
      category: category ?? this.category,
      type: type ?? this.type,
      client: client ?? this.client,
      status: status ?? this.status,
      year: year ?? this.year,
      thumbnail: thumbnail ?? this.thumbnail,
      gallery: gallery ?? this.gallery,
      technologies: technologies ?? this.technologies,
      platforms: platforms ?? this.platforms,
      features: features ?? this.features,
      problem: problem ?? this.problem,
      solution: solution ?? this.solution,
      result: result ?? this.result,
      myRole: myRole ?? this.myRole,
      challenges: challenges ?? this.challenges,
      lessonsLearned: lessonsLearned ?? this.lessonsLearned,
      architectureDescription:
          architectureDescription ?? this.architectureDescription,
      architectureImage: architectureImage ?? this.architectureImage,
      timeline: timeline ?? this.timeline,
      statistics: statistics ?? this.statistics,
      githubUrl: githubUrl ?? this.githubUrl,
      demoUrl: demoUrl ?? this.demoUrl,
      featured: featured ?? this.featured,
      assets: assets ?? this.assets,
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

  Map<String, dynamic> toJson() {
    return {'period': period, 'title': title, 'description': description};
  }

  ProjectTimelineItem copyWith({
    String? period,
    String? title,
    String? description,
  }) {
    return ProjectTimelineItem(
      period: period ?? this.period,
      title: title ?? this.title,
      description: description ?? this.description,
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

  Map<String, dynamic> toJson() {
    return {
      'duration': duration,
      'version': version,
      'modules': modules,
      'screens': screens,
      'linesOfCode': linesOfCode,
      'contributors': contributors,
    };
  }

  ProjectStatistics copyWith({
    String? duration,
    String? version,
    int? modules,
    int? screens,
    int? linesOfCode,
    int? contributors,
  }) {
    return ProjectStatistics(
      duration: duration ?? this.duration,
      version: version ?? this.version,
      modules: modules ?? this.modules,
      screens: screens ?? this.screens,
      linesOfCode: linesOfCode ?? this.linesOfCode,
      contributors: contributors ?? this.contributors,
    );
  }

  static int _parseInt(dynamic value) {
    if (value is int) {
      return value;
    }

    return int.tryParse(value?.toString() ?? '') ?? 0;
  }
}
