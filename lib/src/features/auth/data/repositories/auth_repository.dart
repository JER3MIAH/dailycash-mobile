import 'package:dailycash/src/core/network/app_exceptions.dart';
import 'package:dailycash/src/features/auth/data/datasources/auth_local_datasource.dart';
import 'package:dailycash/src/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:dailycash/src/features/auth/data/models/auth_models.dart';
import 'package:dailycash/src/features/auth/data/models/auth_requests.dart';

class AuthRepository {
  const AuthRepository({
    required this.remoteDatasource,
    required this.localDatasource,
  });

  final AuthRemoteDatasource remoteDatasource;
  final AuthLocalDatasource localDatasource;

  Future<AuthResponse> login(LoginRequest request) async {
    try {
      final response = await remoteDatasource.login(request);
      await _persistSession(response);
      return response;
    } on AppException {
      rethrow;
    } catch (e) {
      throw AppException(message: e.toString());
    }
  }

  Future<void> register(RegisterRequest request) async {
    try {
      await remoteDatasource.register(request);
    } on AppException {
      rethrow;
    } catch (e) {
      throw AppException(message: e.toString());
    }
  }

  Future<AuthResponse> verifyOtp(VerifyOtpRequest request) async {
    try {
      final response = await remoteDatasource.verifyOtp(request);
      await _persistSession(response);
      return response;
    } on AppException {
      rethrow;
    } catch (e) {
      throw AppException(message: e.toString());
    }
  }

  Future<void> resendOtp(ResendOtpRequest request) async {
    try {
      await remoteDatasource.resendOtp(request);
    } on AppException {
      rethrow;
    } catch (e) {
      throw AppException(message: e.toString());
    }
  }

  Future<void> forgotPassword(ForgotPasswordRequest request) async {
    try {
      await remoteDatasource.forgotPassword(request);
    } on AppException {
      rethrow;
    } catch (e) {
      throw AppException(message: e.toString());
    }
  }

  Future<void> resetPassword(ResetPasswordRequest request) async {
    try {
      await remoteDatasource.resetPassword(request);
    } on AppException {
      rethrow;
    } catch (e) {
      throw AppException(message: e.toString());
    }
  }

  Future<UserModel?> getMe() async {
    try {
      return await remoteDatasource.getMe();
    } on AppException {
      rethrow;
    } catch (e) {
      throw AppException(message: e.toString());
    }
  }

  Future<void> logout() async {
    try {
      await remoteDatasource.logout();
    } catch (_) {
      // Always clear local storage even if network request fails.
    } finally {
      await localDatasource.clearAll();
    }
  }

  Future<UserModel> updateProfile({required String name}) async {
    try {
      return await remoteDatasource.updateProfile(name: name);
    } on AppException {
      rethrow;
    } catch (e) {
      throw AppException(message: e.toString());
    }
  }

  Future<BusinessModel> updateBusiness({
    required String id,
    required String name,
    required String type,
  }) async {
    try {
      return await remoteDatasource.updateBusiness(
        id: id,
        name: name,
        type: type,
      );
    } on AppException {
      rethrow;
    } catch (e) {
      throw AppException(message: e.toString());
    }
  }

  Future<BusinessModel> createBusiness(CreateBusinessRequest request) async {
    try {
      final business = await remoteDatasource.createBusiness(request);
      await localDatasource.saveBusinessId(business.id);
      return business;
    } on AppException {
      rethrow;
    } catch (e) {
      throw AppException(message: e.toString());
    }
  }

  Future<bool> hasSession() async {
    final token = await localDatasource.getAccessToken();
    return token != null && token.isNotEmpty;
  }

  Future<void> _persistSession(AuthResponse response) async {
    final businessId = response.user.businesses.isNotEmpty
        ? response.user.businesses.first.id
        : null;

    await localDatasource.saveSession(
      accessToken: response.accessToken,
      refreshToken: response.refreshToken,
      userId: response.user.id,
      businessId: businessId,
    );
  }
}
