import 'package:get/get.dart';
import '../../data/models/lecturer_model.dart';

class AuthService extends GetxService {
  static AuthService get to => Get.find<AuthService>();

  final isLoggedIn = false.obs;

  static final LecturerModel defaultOwner = LecturerModel(
    id: 'owner-aulia-sabril',
    fullName: '',
    email: '',
    nidn: '',
    universityName: '',
    faculty: '',
    studyProgram: '',
    academicRank: '',
    selectedTemplate: 'cyber_dark',
    bio: '',
    isPro: true,
  );

  late final Rx<LecturerModel> currentLecturer;

  @override
  void onInit() {
    super.onInit();
    currentLecturer = Rx<LecturerModel>(defaultOwner);
  }

  void loginAsOwner() {
    currentLecturer.value = defaultOwner;
    isLoggedIn.value = true;
  }

  bool login(String email, String password) {
    if (email.trim().toLowerCase() == defaultOwner.email.toLowerCase() ||
        email.trim().toLowerCase() == 'aulia@admin.com') {
      loginAsOwner();
      return true;
    }

    // Login for newly registered users or any credentials in demo mode
    if (email.isNotEmpty && password.isNotEmpty) {
      if (currentLecturer.value.email.toLowerCase() == email.trim().toLowerCase()) {
        isLoggedIn.value = true;
        return true;
      }
      // Demo fallback login
      currentLecturer.value = currentLecturer.value.copyWith(
        email: email.trim(),
      );
      isLoggedIn.value = true;
      return true;
    }
    return false;
  }

  void registerAndActivateNewLecturer({
    required String fullName,
    required String email,
    required String nidn,
    required String universityName,
    required String studyProgram,
  }) {
    final newLecturer = LecturerModel(
      id: 'lecturer-${DateTime.now().millisecondsSinceEpoch}',
      fullName: fullName,
      email: email,
      nidn: nidn,
      universityName: universityName,
      studyProgram: studyProgram,
      academicRank: 'Tenaga Pendidik',
      selectedTemplate: 'cyber_dark',
      bio: 'Dosen $studyProgram di $universityName.',
      isPro: true, // Pro diaktifkan karena telah order via GoPay
    );

    currentLecturer.value = newLecturer;
    isLoggedIn.value = true;
  }

  void updateProfile(LecturerModel updated) {
    currentLecturer.value = updated;
  }

  void logout() {
    isLoggedIn.value = false;
  }
}
