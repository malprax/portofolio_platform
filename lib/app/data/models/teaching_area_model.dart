import 'model_parsing.dart';

class TeachingAreaModel {
  final String id;
  final String title;
  final String description;
  final String level;
  final String institution;
  final String category;
  final List<String> keywords;
  final int sortOrder;

  const TeachingAreaModel({
    this.id = '',
    required this.title,
    required this.description,
    this.level = '',
    this.institution = '',
    this.category = '',
    this.keywords = const [],
    this.sortOrder = 0,
  });
  factory TeachingAreaModel.fromJson(Map<String, dynamic> json) =>
      TeachingAreaModel(
        id: parseString(json['id']),
        title: parseString(json['title']),
        description: parseString(json['description']),
        level: parseString(json['level']),
        institution: parseString(json['institution']),
        category: parseString(json['category']),
        keywords: parseStringList(json['keywords']),
        sortOrder: parseInt(json['sortOrder']),
      );
  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'level': level,
    'institution': institution,
    'category': category,
    'keywords': keywords,
    'sortOrder': sortOrder,
  };
}
