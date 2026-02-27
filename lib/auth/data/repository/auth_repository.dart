import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Key used to store the auth token in secure storage.
const String _kTokenKey = 'auth_token';

/// Repository handling all authentication operations.
///
/// Responsibilities:
/// - Mock API calls for OTP send/verify
/// - Secure token storage via [FlutterSecureStorage]
/// - No business logic — pure data operations
///
/// In production, the mock delays would be replaced with
/// actual Dio HTTP calls to the backend.
class AuthRepository {
  AuthRepository({required FlutterSecureStorage secureStorage})
    : _secureStorage = secureStorage;

  final FlutterSecureStorage _secureStorage;

  /// Simulates `POST /auth/send-otp`.
  ///
  /// Accepts an email or phone number and returns after a
  /// simulated network delay. In production, this would make
  /// an actual API call via Dio.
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

  /// Simulates `POST /auth/verify-otp`.
  ///
  /// Returns a mock token on success. The mock accepts any
  /// 6-digit OTP as valid. In production, this would validate
  /// against the server.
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

  /// Stores the auth token securely.
  ///
  /// Uses [FlutterSecureStorage] which encrypts data using
  /// AES on Android (EncryptedSharedPreferences) and
  /// Keychain on iOS.
  Future<void> storeToken(String token) async {
    await _secureStorage.write(key: _kTokenKey, value: token);
  }

  /// Retrieves the stored auth token, or null if not present.
  Future<String?> getToken() async {
    return await _secureStorage.read(key: _kTokenKey);
  }

  /// Deletes the auth token from secure storage.
  ///
  /// Called on logout or when a 401 is received.
  Future<void> deleteToken() async {
    await _secureStorage.delete(key: _kTokenKey);
  }

  /// Checks whether a valid token exists in secure storage.
  Future<bool> hasToken() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }
}
