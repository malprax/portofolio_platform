import 'model_parsing.dart';

class EducationModel {
  final String id, degree, field, institution, location, status, description;
  final int startYear, endYear, sortOrder;
  const EducationModel({
    this.id = '',
    this.degree = '',
    this.field = '',
    this.institution = '',
    this.location = '',
    this.startYear = 0,
    this.endYear = 0,
    this.status = '',
    this.description = '',
    this.sortOrder = 0,
  });
  factory EducationModel.fromJson(Map<String, dynamic> json) => EducationModel(
    id: parseString(json['id']),
    degree: parseString(json['degree']),
    field: parseString(json['field']),
    institution: parseString(json['institution']),
    location: parseString(json['location']),
    startYear: parseInt(json['startYear']),
    endYear: parseInt(json['endYear']),
    status: parseString(json['status']),
    description: parseString(json['description']),
    sortOrder: parseInt(json['sortOrder']),
  );
  Map<String, dynamic> toJson() => {
    'id': id,
    'degree': degree,
    'field': field,
    'institution': institution,
    'location': location,
    'startYear': startYear,
    'endYear': endYear,
    'status': status,
    'description': description,
    'sortOrder': sortOrder,
  };
}
