import 'package:flutter_test/flutter_test.dart';
import 'package:portofolio_platform/app/data/models/publication_model.dart';

void main() {
  test('publication safely handles optional URLs and malformed values', () {
    final publication = PublicationModel.fromJson({
      'id': 'paper',
      'title': 'Verified title',
      'sortOrder': '2',
    });

    expect(publication.url, isEmpty);
    expect(publication.doi, isEmpty);
    expect(publication.year, 0);
    expect(publication.sortOrder, 2);
  });
}
