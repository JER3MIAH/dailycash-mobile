import 'package:dailycash/src/core/network/api_client.dart';
import 'package:dailycash/src/core/network/api_endpoints.dart';
import 'package:dailycash/src/features/auth/data/models/auth_models.dart';
import 'package:dailycash/src/features/auth/data/models/auth_requests.dart';

class AuthRemoteDatasource {
  const AuthRemoteDatasource({required this.apiClient});

  final ApiClient apiClient;

  Future<AuthResponse> login(LoginRequest request) =>
      apiClient.post<AuthResponse>(
        ApiEndpoints.login,
        data: request.toJson(),
        parser: (json) =>
            AuthResponse.fromJson(json as Map<String, dynamic>),
      );

  Future<void> register(RegisterRequest request) =>
      apiClient.post<void>(
        ApiEndpoints.register,
        data: request.toJson(),
      );

  Future<AuthResponse> verifyOtp(VerifyOtpRequest request) =>
      apiClient.post<AuthResponse>(
        ApiEndpoints.verifyOtp,
        data: request.toJson(),
        parser: (json) =>
            AuthResponse.fromJson(json as Map<String, dynamic>),
      );

  Future<void> resendOtp(ResendOtpRequest request) =>
      apiClient.post<void>(
        ApiEndpoints.resendOtp,
        data: request.toJson(),
      );

  Future<void> forgotPassword(ForgotPasswordRequest request) =>
      apiClient.post<void>(
        ApiEndpoints.forgotPassword,
        data: request.toJson(),
      );

  Future<void> resetPassword(ResetPasswordRequest request) =>
      apiClient.post<void>(
        ApiEndpoints.resetPassword,
        data: request.toJson(),
      );

  Future<UserModel> getMe() => apiClient.get<UserModel>(
        ApiEndpoints.me,
        parser: (json) =>
            UserModel.fromJson(json as Map<String, dynamic>),
      );

  Future<void> logout() => apiClient.post<void>(ApiEndpoints.logout);

  Future<BusinessModel> createBusiness(CreateBusinessRequest request) =>
      apiClient.post<BusinessModel>(
        ApiEndpoints.business,
        data: request.toJson(),
        parser: (json) =>
            BusinessModel.fromJson(json as Map<String, dynamic>),
      );
}
