class LocalStorageProvider {
  Future<void> saveToken(String token) async {}
  Future<String?> getToken() async => 'dummy_jwt_token';
}
