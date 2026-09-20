enum DharmaCategory { pendidikan, penelitian, pengabdian, penunjang }

class TriDharmaModel {
  final String id;
  final DharmaCategory category;
  final String title;
  final String? description;
  final int year;
  final String? organizer;
  final bool isSyncedPddikti;

  TriDharmaModel({
    required this.id,
    required this.category,
    required this.title,
    this.description,
    required this.year,
    this.organizer,
    this.isSyncedPddikti = false,
  });
}
