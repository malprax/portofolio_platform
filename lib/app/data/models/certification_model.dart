import 'model_parsing.dart';

class CertificationModel {
  final String id,
      title,
      issuer,
      credentialId,
      issuedDate,
      expiryDate,
      credentialUrl,
      description;
  final bool doesNotExpire;
  final int sortOrder;
  const CertificationModel({
    this.id = '',
    this.title = '',
    this.issuer = '',
    this.credentialId = '',
    this.issuedDate = '',
    this.expiryDate = '',
    this.doesNotExpire = false,
    this.credentialUrl = '',
    this.description = '',
    this.sortOrder = 0,
  });
  factory CertificationModel.fromJson(Map<String, dynamic> json) =>
      CertificationModel(
        id: parseString(json['id']),
        title: parseString(json['title']),
        issuer: parseString(json['issuer']),
        credentialId: parseString(json['credentialId']),
        issuedDate: parseString(json['issuedDate']),
        expiryDate: parseString(json['expiryDate']),
        doesNotExpire: parseBool(json['doesNotExpire']),
        credentialUrl: parseString(json['credentialUrl']),
        description: parseString(json['description']),
        sortOrder: parseInt(json['sortOrder']),
      );
  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'issuer': issuer,
    'credentialId': credentialId,
    'issuedDate': issuedDate,
    'expiryDate': expiryDate,
    'doesNotExpire': doesNotExpire,
    'credentialUrl': credentialUrl,
    'description': description,
    'sortOrder': sortOrder,
  };
}
