// Abstract interface so api_client.dart stays decoupled from the auth feature.
// AuthLocalDatasource implements this.
abstract interface class TokenStorage {
  Future<String?> getAccessToken();
  Future<String?> getRefreshToken();
  Future<String?> getBusinessId();
  Future<void> saveAccessToken(String token);
  Future<void> clearAll();
}
