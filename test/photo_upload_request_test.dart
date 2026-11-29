import 'dart:convert';
import 'dart:typed_data';

import 'package:cardcircleclient/core/network/api_logger.dart';
import 'package:cardcircleclient/features/auth/domain/services/auth_service.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

/// Captures what Dio would send over the network.
class CaptureAdapter implements HttpClientAdapter {
  RequestOptions? options;
  final body = <int>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    this.options = options;
    if (requestStream != null) {
      await for (final chunk in requestStream) {
        body.addAll(chunk);
      }
    }
    return ResponseBody.fromString(
      jsonEncode({
        'success': true,
        'message': 'Photo updated successfully',
        'data': {'id': '1', 'photoUrl': 'https://x/photo.jpg'},
      }),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  test('PUT /me/photo sends raw bytes like curl --data-binary', () async {
    final adapter = CaptureAdapter();
    final dio = Dio(BaseOptions(baseUrl: 'https://api.test/v1'))
      ..httpClientAdapter = adapter
      ..interceptors.add(ApiLogger()); // log must stay one line, not per byte
    final bytes = Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xE0, 1, 2, 3]);

    final json = await AuthService(dio)
        .uploadPhoto(bytes: bytes, contentType: 'image/jpeg');

    expect(adapter.options!.method, 'PUT');
    expect(adapter.options!.uri.toString(), 'https://api.test/v1/me/photo');
    expect(adapter.options!.contentType, 'image/jpeg');
    expect(adapter.body, bytes); // exact bytes, not JSON / multipart
    expect(json['data']['photoUrl'], 'https://x/photo.jpg');
  });

  test('DELETE /me/photo', () async {
    final adapter = CaptureAdapter();
    final dio = Dio(BaseOptions(baseUrl: 'https://api.test/v1'))
      ..httpClientAdapter = adapter;
    await AuthService(dio).deletePhoto();
    expect(adapter.options!.method, 'DELETE');
    expect(adapter.options!.path, '/me/photo');
  });
}
