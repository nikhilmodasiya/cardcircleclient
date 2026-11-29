import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_provider.dart';

/// SERVICE = only talks to the API and returns the JSON.
class ConfigService {
  ConfigService(this._dio);
  final Dio _dio;

  /// Public endpoint, called before the session check -> no token.
  Future<Map<String, dynamic>> getConfig() async {
    final response = await _dio.get(
      ApiEndpoints.config,
      options: Options(extra: {'skipAuth': true}),
    );
    return response.data as Map<String, dynamic>;
  }
}

final configServiceProvider = Provider<ConfigService>((ref) {
  // plainDio: no AuthInterceptor, so a bad session can never block this call.
  return ConfigService(ref.read(plainDioProvider));
});
