import 'model_parsing.dart';

class AwardModel {
  final String id, title, issuer, category, description, url;
  final int year, sortOrder;
  const AwardModel({
    this.id = '',
    this.title = '',
    this.issuer = '',
    this.year = 0,
    this.category = '',
    this.description = '',
    this.url = '',
    this.sortOrder = 0,
  });
  factory AwardModel.fromJson(Map<String, dynamic> json) => AwardModel(
    id: parseString(json['id']),
    title: parseString(json['title']),
    issuer: parseString(json['issuer']),
    year: parseInt(json['year']),
    category: parseString(json['category']),
    description: parseString(json['description']),
    url: parseString(json['url']),
    sortOrder: parseInt(json['sortOrder']),
  );
  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'issuer': issuer,
    'year': year,
    'category': category,
    'description': description,
    'url': url,
    'sortOrder': sortOrder,
  };
}
