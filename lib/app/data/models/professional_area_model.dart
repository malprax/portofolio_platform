import 'model_parsing.dart';

class ProfessionalAreaModel {
  final String id;
  final String title;
  final String description;
  final String iconName;
  final List<String> keywords;
  final int sortOrder;

  const ProfessionalAreaModel({
    this.id = '',
    required this.title,
    required this.description,
    this.iconName = '',
    this.keywords = const [],
    this.sortOrder = 0,
  });

  factory ProfessionalAreaModel.fromJson(Map<String, dynamic> json) =>
      ProfessionalAreaModel(
        id: parseString(json['id']),
        title: parseString(json['title']),
        description: parseString(json['description']),
        iconName: parseString(json['iconName']),
        keywords: parseStringList(json['keywords']),
        sortOrder: parseInt(json['sortOrder']),
      );

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'iconName': iconName,
    'keywords': keywords,
    'sortOrder': sortOrder,
  };
}
