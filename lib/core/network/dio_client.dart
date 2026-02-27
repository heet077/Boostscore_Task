import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../auth/auth_providers.dart';

/// Key used to store the auth token in secure storage.
const String _kTokenKey = 'auth_token';

/// Callback type for handling 401 unauthorized responses.
///
/// When the server (or mock API) returns a 401, this callback is invoked
/// so the app can clear state and navigate to the login screen.
typedef OnUnauthorized = void Function();

/// Centralized Dio HTTP client with authentication interceptor.
///
/// Features:
/// - Automatically attaches `Authorization: Bearer <token>` to all requests
/// - Global 401 handler that clears secure storage and triggers logout
/// - No token is ever logged (security best practice)
class DioClient {
  DioClient({
    required FlutterSecureStorage secureStorage,
    OnUnauthorized? onUnauthorized,
  }) : _secureStorage = secureStorage,
       _onUnauthorized = onUnauthorized {
    _dio = Dio(
      BaseOptions(
        // Mock base URL — in production this would be the real API URL
        baseUrl: 'https://api.boostscore.mock/v1',
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    _dio.interceptors.add(
      _AuthInterceptor(
        secureStorage: _secureStorage,
        onUnauthorized: _onUnauthorized,
      ),
    );
  }

  final FlutterSecureStorage _secureStorage;
  final OnUnauthorized? _onUnauthorized;
  late final Dio _dio;

  /// Exposes the underlying [Dio] instance for making requests.
  Dio get dio => _dio;
}

/// Interceptor that attaches the Bearer token and handles 401 responses.
///
/// Security notes:
/// - Token is read from [FlutterSecureStorage] on every request
/// - Token value is never printed/logged
/// - On 401, token is deleted and the unauthorized callback is invoked
class _AuthInterceptor extends Interceptor {
  _AuthInterceptor({required this.secureStorage, this.onUnauthorized});

  final FlutterSecureStorage secureStorage;
  final OnUnauthorized? onUnauthorized;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await secureStorage.read(key: _kTokenKey);
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (err.response?.statusCode == 401) {
      debugPrint('[DioClient] 401 Unauthorized — clearing session');
      await secureStorage.delete(key: _kTokenKey);
      onUnauthorized?.call();
    }
    handler.next(err);
  }
}

/// Provider for [FlutterSecureStorage].
final secureStorageProvider = Provider<FlutterSecureStorage>((ref) {
  return const FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );
});

/// Provider for [DioClient].
///
/// Depends on [secureStorageProvider]. The [onUnauthorized] callback
/// is set up to trigger a global logout via [authStateProvider].
final dioClientProvider = Provider<DioClient>((ref) {
  final storage = ref.watch(secureStorageProvider);
  return DioClient(
    secureStorage: storage,
    onUnauthorized: () {
      // Trigger global logout on 401
      ref.read(authStateProvider.notifier).logout();
    },
  );
});
