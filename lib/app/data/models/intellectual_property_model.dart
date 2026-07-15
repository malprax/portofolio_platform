import 'model_parsing.dart';

class IntellectualPropertyModel {
  final String id,
      title,
      type,
      registrationNumber,
      status,
      description,
      relatedProjectSlug,
      certificateUrl;
  final int year, sortOrder;
  final bool featured;
  const IntellectualPropertyModel({
    this.id = '',
    this.title = '',
    this.type = '',
    this.registrationNumber = '',
    this.year = 0,
    this.status = '',
    this.description = '',
    this.relatedProjectSlug = '',
    this.certificateUrl = '',
    this.featured = false,
    this.sortOrder = 0,
  });
  factory IntellectualPropertyModel.fromJson(Map<String, dynamic> json) =>
      IntellectualPropertyModel(
        id: parseString(json['id']),
        title: parseString(json['title']),
        type: parseString(json['type']),
        registrationNumber: parseString(json['registrationNumber']),
        year: parseInt(json['year']),
        status: parseString(json['status']),
        description: parseString(json['description']),
        relatedProjectSlug: parseString(json['relatedProjectSlug']),
        certificateUrl: parseString(json['certificateUrl']),
        featured: parseBool(json['featured']),
        sortOrder: parseInt(json['sortOrder']),
      );
  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'type': type,
    'registrationNumber': registrationNumber,
    'year': year,
    'status': status,
    'description': description,
    'relatedProjectSlug': relatedProjectSlug,
    'certificateUrl': certificateUrl,
    'featured': featured,
    'sortOrder': sortOrder,
  };
}
