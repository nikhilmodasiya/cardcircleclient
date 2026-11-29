import 'dart:async' show runZonedGuarded;
import 'dart:io' show HttpHeaders;

import 'package:dio/dio.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'dio_provider.dart';

/// Images served by OUR API (e.g. user.photoUrl =
/// https://api-stag.cardcircle.in/v1/users/{id}/photo/{hash}) need the
/// Bearer token. Without it the server returns 401.
///
/// This cache manager downloads them with the app's [dioProvider], so they get:
/// - the Authorization header (AuthInterceptor)
/// - automatic token refresh + retry on 401
/// - disk + memory cache (the hash in the URL changes when the photo changes,
///   so a new photo is a new cache entry, the old one simply expires)
///
/// Cleared on logout so the next user never sees the previous user's photo.
class AuthImageCacheManager extends CacheManager with ImageCacheManager {
  AuthImageCacheManager(Dio dio)
    : super(
        Config(
          key,
          stalePeriod: const Duration(days: 30),
          maxNrOfCacheObjects: 200,
          fileService: _DioFileService(dio),
        ),
      );

  static const key = 'authImageCache';
}

final authImageCacheProvider = Provider<AuthImageCacheManager>(
  (ref) => AuthImageCacheManager(ref.read(dioProvider)),
);

/// Best-effort wipe on logout. Never throws: a cache problem must not
/// block the user from logging out.
void clearAuthImageCache(Ref ref) {
  runZonedGuarded(() async {
    await ref.read(authImageCacheProvider).emptyCache();
  }, (_, _) {});
}

/// True when [url] points at our API (needs the token).
bool isApiUrl(String url) {
  final host = Uri.tryParse(url)?.host;
  return host != null && host == Uri.parse(apiBaseUrl).host;
}

class _DioFileService extends FileService {
  _DioFileService(this._dio);
  final Dio _dio;

  @override
  Future<FileServiceResponse> get(
    String url, {
    Map<String, String>? headers,
  }) async {
    final res = await _dio.get<List<int>>(
      url,
      options: Options(
        responseType: ResponseType.bytes,
        headers: {...?headers, 'Accept': 'image/*'},
        // Let the cache manager see 404 etc. instead of throwing.
        validateStatus: (s) => s != null && s < 500 && s != 401,
      ),
    );
    return _DioImageResponse(res);
  }
}

class _DioImageResponse implements FileServiceResponse {
  _DioImageResponse(this._res);

  final Response<List<int>> _res;
  final DateTime _receivedAt = DateTime.now();

  String? _header(String name) => _res.headers.value(name);

  @override
  Stream<List<int>> get content => Stream.value(_res.data ?? const []);

  @override
  int? get contentLength => _res.data?.length;

  @override
  int get statusCode => _res.statusCode ?? 0;

  @override
  String? get eTag => _header(HttpHeaders.etagHeader);

  /// Uses Cache-Control max-age if the server sends it, else 30 days
  /// (the URL already changes when the photo changes).
  @override
  DateTime get validTill {
    final control = _header(HttpHeaders.cacheControlHeader) ?? '';
    for (final part in control.split(',')) {
      final s = part.trim().toLowerCase();
      if (s == 'no-cache' || s == 'no-store') return _receivedAt;
      if (s.startsWith('max-age=')) {
        final secs = int.tryParse(s.substring(8)) ?? 0;
        if (secs > 0) return _receivedAt.add(Duration(seconds: secs));
      }
    }
    return _receivedAt.add(const Duration(days: 30));
  }

  @override
  String get fileExtension {
    final type = _header(HttpHeaders.contentTypeHeader) ?? '';
    if (type.contains('png')) return '.png';
    if (type.contains('webp')) return '.webp';
    if (type.contains('heic')) return '.heic';
    if (type.contains('gif')) return '.gif';
    return '.jpg';
  }
}
