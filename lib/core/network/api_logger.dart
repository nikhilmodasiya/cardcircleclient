import 'dart:convert' show JsonEncoder;

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show debugPrint, kDebugMode;

/// Prints every API call in DEBUG mode only:
/// method + endpoint, headers, request body, status, response body, time taken.
/// In release builds nothing is printed (tokens and personal data stay private).
///
/// Add it AFTER AuthInterceptor so the Authorization header is included.
class ApiLogger extends Interceptor {
  static const _encoder = JsonEncoder.withIndent('  ');
  static const _startKey = 'api_logger_start';

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (kDebugMode) {
      options.extra[_startKey] = DateTime.now();
      _print([
        '┌── REQUEST ─────────────────────────────────',
        '│ ${options.method} ${options.uri}',
        '│ Headers: ${_pretty(options.headers)}',
        if (options.data != null) '│ Body: ${_pretty(options.data)}',
        '└────────────────────────────────────────────',
      ]);
    }
    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    if (kDebugMode) {
      final req = response.requestOptions;
      _print([
        '┌── RESPONSE ${response.statusCode} ${_took(req)}──────────────────',
        '│ ${req.method} ${req.uri}',
        '│ Body: ${_pretty(response.data)}',
        '└────────────────────────────────────────────',
      ]);
    }
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (kDebugMode) {
      final req = err.requestOptions;
      _print([
        '┌── ERROR ${err.response?.statusCode ?? err.type.name} ${_took(req)}──────────────────',
        '│ ${req.method} ${req.uri}',
        if (err.response?.data != null)
          '│ Body: ${_pretty(err.response?.data)}'
        else
          '│ Message: ${err.message}',
        '└────────────────────────────────────────────',
      ]);
    }
    handler.next(err);
  }

  String _took(RequestOptions req) {
    final start = req.extra[_startKey];
    if (start is! DateTime) return '';
    return '(${DateTime.now().difference(start).inMilliseconds} ms) ';
  }

  String _pretty(Object? data) {
    // File uploads/downloads (e.g. PUT /me/photo): print a summary, not
    // every byte. Uint8List is a List<int>, so check it before JSON.
    if (data is List<int>) return '<binary ${_size(data.length)}>';
    if (data is Stream) return '<stream>';
    if (data is FormData) {
      final names = data.files.map((f) => f.value.filename ?? f.key).join(', ');
      return '<form-data fields: ${data.fields.length}, files: [$names]>';
    }
    try {
      return data is Map || data is List ? _encoder.convert(data) : '$data';
    } catch (_) {
      return '$data';
    }
  }

  /// 245760 -> "240.0 KB"
  String _size(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  /// debugPrint line by line, so long JSON isn't cut off in the console.
  void _print(List<String> lines) {
    for (final line in lines.join('\n').split('\n')) {
      debugPrint(
        line.startsWith('│') || line.startsWith('┌') || line.startsWith('└')
            ? line
            : '│ $line',
      );
    }
  }
}
