import 'model_parsing.dart';

class ProfessionalProfileModel {
  final String fullName, professionalTitle, academicTitle, biography;
  final String currentInstitution, department, location, email;
  final String website, linkedInUrl, githubUrl, scholarUrl, researchGateUrl;
  final String orcidUrl, profileImage, cvUrl;

  const ProfessionalProfileModel({
    this.fullName = '',
    this.professionalTitle = '',
    this.academicTitle = '',
    this.biography = '',
    this.currentInstitution = '',
    this.department = '',
    this.location = '',
    this.email = '',
    this.website = '',
    this.linkedInUrl = '',
    this.githubUrl = '',
    this.scholarUrl = '',
    this.researchGateUrl = '',
    this.orcidUrl = '',
    this.profileImage = '',
    this.cvUrl = '',
  });

  factory ProfessionalProfileModel.fromJson(Map<String, dynamic> json) =>
      ProfessionalProfileModel(
        fullName: parseString(json['fullName']),
        professionalTitle: parseString(json['professionalTitle']),
        academicTitle: parseString(json['academicTitle']),
        biography: parseString(json['biography']),
        currentInstitution: parseString(json['currentInstitution']),
        department: parseString(json['department']),
        location: parseString(json['location']),
        email: parseString(json['email']),
        website: parseString(json['website']),
        linkedInUrl: parseString(json['linkedInUrl']),
        githubUrl: parseString(json['githubUrl']),
        scholarUrl: parseString(json['scholarUrl']),
        researchGateUrl: parseString(json['researchGateUrl']),
        orcidUrl: parseString(json['orcidUrl']),
        profileImage: parseString(json['profileImage']),
        cvUrl: parseString(json['cvUrl']),
      );

  Map<String, dynamic> toJson() => {
    'fullName': fullName,
    'professionalTitle': professionalTitle,
    'academicTitle': academicTitle,
    'biography': biography,
    'currentInstitution': currentInstitution,
    'department': department,
    'location': location,
    'email': email,
    'website': website,
    'linkedInUrl': linkedInUrl,
    'githubUrl': githubUrl,
    'scholarUrl': scholarUrl,
    'researchGateUrl': researchGateUrl,
    'orcidUrl': orcidUrl,
    'profileImage': profileImage,
    'cvUrl': cvUrl,
  };
}
