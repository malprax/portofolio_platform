import '../models/lecturer_model.dart';
import '../providers/pddikti_provider.dart';

abstract class LecturerRepository {
  Future<LecturerModel?> getProfileByNidn(String nidn);
}

class LecturerRepositoryImpl implements LecturerRepository {
  final PddiktiProvider provider;
  LecturerRepositoryImpl({required this.provider});

  @override
  Future<LecturerModel?> getProfileByNidn(String nidn) async {
    return null;
  }
}
