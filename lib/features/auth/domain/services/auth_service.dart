import 'dart:typed_data' show Uint8List;

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_provider.dart';

/// SERVICE = only talks to the API and returns the JSON.
/// No parsing, no UI, no state. Dio throws on 4xx/5xx; the repo catches it.
class AuthService {
  AuthService(this._dio);
  final Dio _dio;

  /// No token needed for these two calls.
  static final _noAuth = Options(extra: {'skipAuth': true});

  Future<Map<String, dynamic>> sendOtp({required String phone}) async {
    final response = await _dio.post(
      ApiEndpoints.sendOtp,
      data: {'phone': phone},
      options: _noAuth,
    );
    return response.data as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> resendOtp({required String challengeId}) async {
    final response = await _dio.post(
      ApiEndpoints.resendOtp,
      data: {'challengeId': challengeId},
      options: _noAuth,
    );
    return response.data as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> verifyOtp({
    required String challengeId,
    required String code,
    required Map<String, dynamic> device,
    required List<Map<String, String>> consents,
  }) async {
    final response = await _dio.post(
      ApiEndpoints.verifyOtp,
      data: {
        'challengeId': challengeId,
        'code': code,
        'device': device,
        'consents': consents,
      },
      options: _noAuth,
    );
    return response.data as Map<String, dynamic>;
  }

  /// name (optional) helps the server build better suggestions.
  Future<Map<String, dynamic>> checkUsername({
    required String username,
    String? name,
  }) async {
    final response = await _dio.get(
      ApiEndpoints.usernameAvailable,
      queryParameters: {
        'username': username,
        if (name != null && name.isNotEmpty) 'name': name,
      },
    );
    return response.data as Map<String, dynamic>;
  }

  /// Token is added automatically by AuthInterceptor.
  Future<Map<String, dynamic>> getMe() async {
    final response = await _dio.get(ApiEndpoints.me);
    return response.data as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> updateMe({
    required String username,
    required String name,
    String? email, // optional in the design -> only sent when filled
    required String dob,
  }) async {
    final response = await _dio.put(
      ApiEndpoints.me,
      data: {
        'username': username,
        'name': name,
        if (email != null && email.isNotEmpty) 'email': email,
        'dob': dob,
      },
    );
    return response.data as Map<String, dynamic>;
  }

  /// PUT /me/photo — body is the raw image bytes (like curl --data-binary).
  /// contentType: "image/jpeg", "image/png" ...
  Future<Map<String, dynamic>> uploadPhoto({
    required Uint8List bytes,
    required String contentType,
  }) async {
    final response = await _dio.put(
      ApiEndpoints.mePhoto,
      data: bytes, // Uint8List -> sent as-is, and can be re-sent after refresh
      options: Options(
        contentType: contentType,
        headers: {Headers.contentLengthHeader: bytes.length},
      ),
    );
    return response.data as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> deletePhoto() async {
    final response = await _dio.delete(ApiEndpoints.mePhoto);
    return response.data as Map<String, dynamic>;
  }

  /// all: true would log out every device.
  Future<Map<String, dynamic>> logout({bool all = false}) async {
    final response = await _dio.post(ApiEndpoints.logout, data: {'all': all});
    return response.data as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> deleteAccount() async {
    final response = await _dio.post(ApiEndpoints.deleteAccount);
    return response.data as Map<String, dynamic>;
  }
}

final authServiceProvider = Provider<AuthService>((ref) {
  return AuthService(ref.read(dioProvider));
});
