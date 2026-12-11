import 'package:dailycash/src/core/network/token_storage.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

// Keys stored in encrypted secure storage.
abstract final class _Keys {
  static const String accessToken = 'access_token';
  static const String refreshToken = 'refresh_token';
  static const String businessId = 'business_id';
  static const String userId = 'user_id';
}

class AuthLocalDatasource implements TokenStorage {
  AuthLocalDatasource({required this.secureStorage});

  final FlutterSecureStorage secureStorage;

  @override
  Future<String?> getAccessToken() =>
      secureStorage.read(key: _Keys.accessToken);

  @override
  Future<String?> getRefreshToken() =>
      secureStorage.read(key: _Keys.refreshToken);

  @override
  Future<String?> getBusinessId() =>
      secureStorage.read(key: _Keys.businessId);

  Future<String?> getUserId() => secureStorage.read(key: _Keys.userId);

  @override
  Future<void> saveAccessToken(String token) =>
      secureStorage.write(key: _Keys.accessToken, value: token);

  Future<void> saveRefreshToken(String token) =>
      secureStorage.write(key: _Keys.refreshToken, value: token);

  Future<void> saveBusinessId(String id) =>
      secureStorage.write(key: _Keys.businessId, value: id);

  Future<void> saveUserId(String id) =>
      secureStorage.write(key: _Keys.userId, value: id);

  Future<void> saveSession({
    required String accessToken,
    required String refreshToken,
    required String userId,
    String? businessId,
  }) async {
    await Future.wait([
      secureStorage.write(key: _Keys.accessToken, value: accessToken),
      secureStorage.write(key: _Keys.refreshToken, value: refreshToken),
      secureStorage.write(key: _Keys.userId, value: userId),
      if (businessId != null)
        secureStorage.write(key: _Keys.businessId, value: businessId),
    ]);
  }

  @override
  Future<void> clearAll() => secureStorage.deleteAll();
}
