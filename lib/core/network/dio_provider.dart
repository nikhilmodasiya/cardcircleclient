import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/auth/provider/auth_provider.dart';
import '../security/token_storage.dart';
import 'api_logger.dart';
import 'auth_interceptor.dart';

/// flutter run --dart-define=API_BASE_URL=https://api.cardcircle.in/v1
const apiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'https://api-stag.cardcircle.in/v1',
);

BaseOptions _options() => BaseOptions(
  baseUrl: apiBaseUrl,
  connectTimeout: const Duration(seconds: 15),
  receiveTimeout: const Duration(seconds: 20),
  headers: {'Accept': 'application/json'},
);

/// Client without AuthInterceptor (used for token refresh and request retries).
/// Only the debug logger is added, so refresh/retry calls are printed too.
final plainDioProvider = Provider<Dio>((ref) {
  return Dio(_options())..interceptors.add(ApiLogger());
});

/// App-wide client. Add certificate pinning to its HttpClientAdapter in production.
/// ApiLogger prints only in debug mode (no PII/token leakage in release).
final dioProvider = Provider<Dio>((ref) {
  final dio = Dio(_options());
  dio.interceptors.add(
    AuthInterceptor(
      storage: ref.read(tokenStorageProvider),
      plainDio: ref.read(plainDioProvider),
      // Lazy read at call time avoids a provider Acycle.
      onSessionExpired: () => ref.read(authProvider.notifier).forceLogout(),
    ),
  );
  // After AuthInterceptor, so the logged headers include Authorization.
  dio.interceptors.add(ApiLogger());
  return dio;
});
