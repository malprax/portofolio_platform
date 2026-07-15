import 'model_parsing.dart';

class PublicationModel {
  final String id;
  final String title;
  final List<String> authors;
  final String publicationType;
  final String venue;
  final int year;
  final String status;
  final String abstractText, doi, url, pdfUrl, citation, relatedProjectSlug;
  final bool featured;
  final int sortOrder;

  const PublicationModel({
    this.id = '',
    required this.title,
    this.authors = const [],
    this.publicationType = '',
    this.venue = '',
    this.year = 0,
    this.status = '',
    this.abstractText = '',
    this.doi = '',
    this.url = '',
    this.pdfUrl = '',
    this.citation = '',
    this.relatedProjectSlug = '',
    this.featured = false,
    this.sortOrder = 0,
  });
  factory PublicationModel.fromJson(Map<String, dynamic> json) =>
      PublicationModel(
        id: parseString(json['id']),
        title: parseString(json['title']),
        authors: parseStringList(json['authors']),
        publicationType: parseString(json['publicationType']),
        venue: parseString(json['venue']),
        year: parseInt(json['year']),
        status: parseString(json['status']),
        abstractText: parseString(json['abstractText']),
        doi: parseString(json['doi']),
        url: parseString(json['url']),
        pdfUrl: parseString(json['pdfUrl']),
        citation: parseString(json['citation']),
        relatedProjectSlug: parseString(json['relatedProjectSlug']),
        featured: parseBool(json['featured']),
        sortOrder: parseInt(json['sortOrder']),
      );
  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'authors': authors,
    'publicationType': publicationType,
    'venue': venue,
    'year': year,
    'status': status,
    'abstractText': abstractText,
    'doi': doi,
    'url': url,
    'pdfUrl': pdfUrl,
    'citation': citation,
    'relatedProjectSlug': relatedProjectSlug,
    'featured': featured,
    'sortOrder': sortOrder,
  };
}
