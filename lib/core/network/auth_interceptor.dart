import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show debugPrint, kDebugMode;

import '../../features/auth/models/auth_tokens.dart';
import '../security/token_storage.dart';
import 'api_endpoints.dart';

/// Attaches the access token and transparently refreshes it on 401.
/// QueuedInterceptor serialises errors, so concurrent 401s trigger ONE refresh.
class AuthInterceptor extends QueuedInterceptor {
  AuthInterceptor({
    required this.storage,
    required this.plainDio,
    required this.onSessionExpired,
  });

  final TokenStorage storage;
  final Dio plainDio; // no interceptors -> no refresh loops
  final void Function() onSessionExpired;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (options.extra['skipAuth'] != true) {
      final token = await storage.accessToken;
      if (token != null) options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final req = err.requestOptions;
    final is401 = err.response?.statusCode == 401;
    if (!is401 || req.extra['skipAuth'] == true) return handler.next(err);

    // Another queued request may have already refreshed the token.
    final current = await storage.accessToken;
    if (current != null && req.headers['Authorization'] != 'Bearer $current') {
      return _retry(req, current, handler);
    }

    if (kDebugMode) {
      debugPrint(
        'ApiLogger: 401 on ${req.path} -> refreshing token and retrying',
      );
    }
    final refresh = await storage.refreshToken;
    if (refresh == null) {
      onSessionExpired();
      return handler.next(err);
    }

    try {
      final res = await plainDio.post(
        ApiEndpoints.refresh,
        data: {'refreshToken': refresh},
      );
      // Response is wrapped: { success, message, data: { accessToken, ... } }
      final body = res.data as Map<String, dynamic>;
      final data = (body['data'] as Map?)?.cast<String, dynamic>() ?? body;
      final tokens = AuthTokens.fromJson(data);
      if (tokens.accessToken.isEmpty) throw StateError('No access token');
      await storage.save(tokens); // refresh token rotates -> save both
      return await _retry(req, tokens.accessToken, handler);
    } on DioException catch (e) {
      // Only log out when the server REJECTS the refresh token
      // (REFRESH_INVALID, 4xx). No internet / timeout / 5xx -> keep the
      // session so the user is still logged in when the network is back.
      final code = e.response?.statusCode;
      if (code != null && code >= 400 && code < 500) onSessionExpired();
      return handler.next(err);
    } catch (_) {
      return handler.next(err);
    }
  }

  Future<void> _retry(
    RequestOptions req,
    String token,
    ErrorInterceptorHandler handler,
  ) async {
    try {
      req.headers['Authorization'] = 'Bearer $token';
      handler.resolve(await plainDio.fetch(req));
    } on DioException catch (e) {
      handler.next(e);
    }
  }
}
