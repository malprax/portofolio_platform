import 'model_parsing.dart';

class ProfessionalExperienceModel {
  final String id,
      role,
      institution,
      department,
      location,
      startDate,
      endDate,
      description;
  final bool isCurrent;
  final List<String> highlights;
  final int sortOrder;
  const ProfessionalExperienceModel({
    this.id = '',
    this.role = '',
    this.institution = '',
    this.department = '',
    this.location = '',
    this.startDate = '',
    this.endDate = '',
    this.isCurrent = false,
    this.description = '',
    this.highlights = const [],
    this.sortOrder = 0,
  });
  factory ProfessionalExperienceModel.fromJson(Map<String, dynamic> json) =>
      ProfessionalExperienceModel(
        id: parseString(json['id']),
        role: parseString(json['role']),
        institution: parseString(json['institution']),
        department: parseString(json['department']),
        location: parseString(json['location']),
        startDate: parseString(json['startDate']),
        endDate: parseString(json['endDate']),
        isCurrent: parseBool(json['isCurrent']),
        description: parseString(json['description']),
        highlights: parseStringList(json['highlights']),
        sortOrder: parseInt(json['sortOrder']),
      );
  Map<String, dynamic> toJson() => {
    'id': id,
    'role': role,
    'institution': institution,
    'department': department,
    'location': location,
    'startDate': startDate,
    'endDate': endDate,
    'isCurrent': isCurrent,
    'description': description,
    'highlights': highlights,
    'sortOrder': sortOrder,
  };
}
