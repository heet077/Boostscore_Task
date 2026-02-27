import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

const String _kTokenKey = 'auth_token';

class AuthRepository {
  AuthRepository({required FlutterSecureStorage secureStorage})
    : _secureStorage = secureStorage;

  final FlutterSecureStorage _secureStorage;

  Future<bool> sendOtp(String emailOrPhone) async {
    // Simulate network latency
    await Future.delayed(const Duration(milliseconds: 1500));

    // Mock: always succeeds for any non-empty input
    if (emailOrPhone.isEmpty) {
      throw Exception('Email or phone number is required');
    }

    debugPrint('[AuthRepo] OTP sent to $emailOrPhone (mock)');
    return true;
  }

  Future<String> verifyOtp({
    required String emailOrPhone,
    required String otp,
  }) async {
    // Simulate network latency
    await Future.delayed(const Duration(milliseconds: 2000));

    // Mock validation: any 6-digit code is "correct"
    if (otp.length != 6) {
      throw Exception('Invalid OTP. Please enter a 6-digit code.');
    }

    // Mock token generation
    const mockToken = 'mock_token_boostscore_2026';
    return mockToken;
  }

  Future<void> storeToken(String token) async {
    await _secureStorage.write(key: _kTokenKey, value: token);
  }

  Future<String?> getToken() async {
    return await _secureStorage.read(key: _kTokenKey);
  }

  Future<void> deleteToken() async {
    await _secureStorage.delete(key: _kTokenKey);
  }

  Future<bool> hasToken() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }
}
