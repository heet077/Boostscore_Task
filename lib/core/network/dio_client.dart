import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../auth/auth_providers.dart';

const String _kTokenKey = 'auth_token';

typedef OnUnauthorized = void Function();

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

  Dio get dio => _dio;
}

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

final secureStorageProvider = Provider<FlutterSecureStorage>((ref) {
  return const FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );
});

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
