import 'package:dailycash/src/core/network/network_providers.dart';
import 'package:dailycash/src/core/services/cache_service.dart';
import 'package:dailycash/src/features/auth/data/datasources/auth_local_datasource.dart';
import 'package:dailycash/src/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:dailycash/src/features/auth/data/models/auth_models.dart';
import 'package:dailycash/src/features/auth/data/models/auth_requests.dart';
import 'package:dailycash/src/features/auth/data/repositories/auth_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// ── DI providers ─────────────────────────────────────────────────────────────

final authLocalDatasourceProvider = Provider<AuthLocalDatasource>((ref) {
  throw UnimplementedError('authLocalDatasourceProvider must be overridden');
});

final authRemoteDatasourceProvider = Provider<AuthRemoteDatasource>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return AuthRemoteDatasource(apiClient: apiClient);
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(
    remoteDatasource: ref.watch(authRemoteDatasourceProvider),
    localDatasource: ref.watch(authLocalDatasourceProvider),
  );
});

// ── Auth state ────────────────────────────────────────────────────────────────

enum AuthStatus { checking, authenticated, setupRequired, unauthenticated }

class AuthState {
  const AuthState({
    required this.status,
    this.user,
    this.error,
  });

  final AuthStatus status;
  final UserModel? user;
  final String? error;

  AuthState copyWith({
    AuthStatus? status,
    UserModel? user,
    String? error,
  }) =>
      AuthState(
        status: status ?? this.status,
        user: user ?? this.user,
        error: error,
      );
}

// ── Notifier ──────────────────────────────────────────────────────────────────

final authProvider = NotifierProvider<AuthNotifier, AuthState>(
  AuthNotifier.new,
);

class AuthNotifier extends Notifier<AuthState> {
  @override
  AuthState build() {
    _checkSession();
    return const AuthState(status: AuthStatus.checking);
  }

  AuthRepository get _repo => ref.read(authRepositoryProvider);

  Future<void> _checkSession() async {
    try {
      final hasSession = await _repo.hasSession();
      if (!hasSession) {
        state = const AuthState(status: AuthStatus.unauthenticated);
        return;
      }

      final user = await _repo.getMe();
      if (user == null) {
        state = const AuthState(status: AuthStatus.unauthenticated);
        return;
      }

      state = AuthState(
        status: user.hasSetupBusiness
            ? AuthStatus.authenticated
            : AuthStatus.setupRequired,
        user: user,
      );
    } catch (_) {
      state = const AuthState(status: AuthStatus.unauthenticated);
    }
  }

  Future<void> login({required String email, required String password}) async {
    state = state.copyWith(error: null);
    try {
      final response = await _repo.login(
        LoginRequest(email: email, password: password),
      );
      // Tokens are now stored; fetch the full profile which includes businesses.
      final user = await _repo.getMe() ?? response.user;
      state = AuthState(
        status: user.hasSetupBusiness
            ? AuthStatus.authenticated
            : AuthStatus.setupRequired,
        user: user,
      );
    } catch (e) {
      state = AuthState(
        status: AuthStatus.unauthenticated,
        error: e.toString(),
      );
      rethrow;
    }
  }

  Future<void> register({
    required String email,
    required String name,
    required String password,
    String? referralCode,
  }) async {
    await _repo.register(
      RegisterRequest(
        email: email,
        name: name,
        password: password,
        referralCode: referralCode,
      ),
    );
  }

  Future<void> verifyOtp({
    required String email,
    required String otp,
  }) async {
    final response = await _repo.verifyOtp(
      VerifyOtpRequest(email: email, otp: otp),
    );
    final user = await _repo.getMe() ?? response.user;
    state = AuthState(
      status: user.hasSetupBusiness
          ? AuthStatus.authenticated
          : AuthStatus.setupRequired,
      user: user,
    );
  }

  Future<void> setupBusiness({
    required String name,
    required String type,
  }) async {
    final business = await _repo.createBusiness(
      CreateBusinessRequest(name: name, type: type),
    );
    final updatedUser = state.user;
    if (updatedUser != null) {
      state = AuthState(
        status: AuthStatus.authenticated,
        user: UserModel(
          id: updatedUser.id,
          email: updatedUser.email,
          name: updatedUser.name,
          username: updatedUser.username,
          referralCode: updatedUser.referralCode,
          referralBalance: updatedUser.referralBalance,
          role: updatedUser.role,
          phone: updatedUser.phone,
          businesses: [business, ...updatedUser.businesses],
          subscription: updatedUser.subscription,
        ),
      );
    }
  }

  Future<void> logout() async {
    await _repo.logout();
    await CacheService.clear();
    state = const AuthState(status: AuthStatus.unauthenticated);
  }

  Future<void> refreshUser() async {
    final user = await _repo.getMe();
    if (user != null) {
      state = state.copyWith(user: user);
    }
  }

  Future<void> updateProfile({required String name}) async {
    final updated = await _repo.updateProfile(name: name);
    state = state.copyWith(user: updated);
  }

  Future<void> updateBusiness({
    required String id,
    required String name,
    required String type,
  }) async {
    await _repo.updateBusiness(id: id, name: name, type: type);
    await refreshUser();
  }

  void clearError() => state = state.copyWith(error: null);
}
