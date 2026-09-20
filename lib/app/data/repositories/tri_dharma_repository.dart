import '../models/tri_dharma_model.dart';

abstract class ITriDharmaRepository {
  Future<List<TriDharmaModel>> getActivities(String userId);
  Future<bool> addActivity(TriDharmaModel activity);
}

class TriDharmaRepository implements ITriDharmaRepository {
  @override
  Future<List<TriDharmaModel>> getActivities(String userId) async {
    return [
      TriDharmaModel(
        id: '1',
        userId: userId,
        category: DharmaCategory.penelitian,
        title: 'Machine Learning untuk Deteksi Hama Padi',
        year: 2025,
        publisherOrOrganizer: 'IEEE Scopus Q2',
      ),
    ];
  }

  @override
  Future<bool> addActivity(TriDharmaModel activity) async {
    return true;
  }
}
