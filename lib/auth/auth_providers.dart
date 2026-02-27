import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/dio_client.dart';
import 'data/models/auth_state.dart';
import 'data/repository/auth_repository.dart';

/// Provider for the [AuthRepository].
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final storage = ref.watch(secureStorageProvider);
  return AuthRepository(secureStorage: storage);
});

/// Main auth state provider using [StateNotifier].
///
/// Manages the entire authentication lifecycle:
/// 1. Initial token check on app launch
/// 2. OTP send and verify flow
/// 3. Logout with state cleanup
final authStateProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final repo = ref.watch(authRepositoryProvider);
  return AuthNotifier(repository: repo);
});

/// Derived provider for simple bool check — used by router redirects.
final isAuthenticatedProvider = Provider<bool>((ref) {
  return ref.watch(authStateProvider).isAuthenticated;
});

/// Notifier that manages auth state transitions.
///
/// Follows the pattern: UI → Provider → Repository → API
/// No business logic resides in UI widgets.
class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier({required AuthRepository repository})
    : _repository = repository,
      super(const AuthState());

  final AuthRepository _repository;

  /// Checks secure storage for an existing token on app launch.
  ///
  /// If a token exists, the user is considered authenticated
  /// and will be redirected to the dashboard.
  Future<void> checkAuthStatus() async {
    state = state.copyWith(status: AuthStatus.loading);
    try {
      final hasToken = await _repository.hasToken();
      if (hasToken) {
        final token = await _repository.getToken();
        state = state.copyWith(status: AuthStatus.authenticated, token: token);
      } else {
        state = state.copyWith(status: AuthStatus.unauthenticated);
      }
    } catch (e) {
      debugPrint('[AuthNotifier] Error checking auth: $e');
      state = state.copyWith(status: AuthStatus.unauthenticated);
    }
  }

  /// Initiates the OTP flow by sending a one-time password.
  Future<void> sendOtp(String emailOrPhone) async {
    state = state.copyWith(
      status: AuthStatus.loading,
      emailOrPhone: emailOrPhone,
    );
    try {
      await _repository.sendOtp(emailOrPhone);
      state = state.copyWith(
        status: AuthStatus.otpSent,
        emailOrPhone: emailOrPhone,
      );
    } catch (e) {
      state = state.copyWith(
        status: AuthStatus.error,
        errorMessage: e.toString(),
      );
    }
  }

  /// Verifies the user-entered OTP and stores the token on success.
  Future<void> verifyOtp(String otp) async {
    state = state.copyWith(status: AuthStatus.loading);
    try {
      final token = await _repository.verifyOtp(
        emailOrPhone: state.emailOrPhone ?? '',
        otp: otp,
      );
      await _repository.storeToken(token);
      state = state.copyWith(status: AuthStatus.authenticated, token: token);
    } catch (e) {
      state = state.copyWith(
        status: AuthStatus.error,
        errorMessage: e.toString(),
      );
    }
  }

  /// Logs out the user by clearing the token and resetting state.
  ///
  /// Called when:
  /// - User taps logout
  /// - A 401 response is received globally
  Future<void> logout() async {
    await _repository.deleteToken();
    state = const AuthState(status: AuthStatus.unauthenticated);
  }
}
