import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/dio_client.dart';
import 'data/models/auth_state.dart';
import 'data/repository/auth_repository.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final storage = ref.watch(secureStorageProvider);
  return AuthRepository(secureStorage: storage);
});

final authStateProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final repo = ref.watch(authRepositoryProvider);
  return AuthNotifier(repository: repo);
});

final isAuthenticatedProvider = Provider<bool>((ref) {
  return ref.watch(authStateProvider).isAuthenticated;
});

class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier({required AuthRepository repository})
    : _repository = repository,
      super(const AuthState());

  final AuthRepository _repository;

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

  Future<void> logout() async {
    await _repository.deleteToken();
    state = const AuthState(status: AuthStatus.unauthenticated);
  }
}
