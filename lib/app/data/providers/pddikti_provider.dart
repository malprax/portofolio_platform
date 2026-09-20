import 'package:get/get.dart';

class PddiktiProvider extends GetConnect {
  Future<Response> fetchLecturerByNidn(String nidn) async {
    return get('https://api-pddikti.kemdikbud.go.id/dosen/$nidn');
  }
}
