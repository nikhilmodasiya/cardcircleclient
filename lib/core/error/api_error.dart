import 'package:dio/dio.dart';

/// One error type for every API. The UI shows [message].
///
/// Backend error shape:
/// { "success": false, "message": "...", "code": "OTP_EXPIRED",
///   "data": { "retryAfterSec": 10, "requestId": "..." } }
class ApiError {
  const ApiError(
    this.message, {
    this.code,
    this.retryAfterSec,
    this.userIds = const [],
  });

  final String message;
  final String? code; // OTP_EXPIRED, OTP_RESEND_TOO_SOON, UNAUTHENTICATED...
  final int? retryAfterSec; // only for OTP_RESEND_TOO_SOON
  /// The people the error is about, e.g. NOT_FOLLOWING (group members the
  /// user doesn't follow).
  final List<String> userIds;

  static const String notFollowing = 'NOT_FOLLOWING';

  static const somethingWrong = ApiError(
    'Something went wrong. Please try again.',
  );
  static const noInternet = ApiError(
    'No internet connection or request timed out.',
    code: 'NETWORK',
  );

  factory ApiError.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map ? json['data'] as Map : const {};
    return ApiError(
      json['message']?.toString() ?? somethingWrong.message,
      code: json['code']?.toString(),
      retryAfterSec: (data['retryAfterSec'] as num?)?.toInt(),
      userIds: [for (final id in (data['userIds'] as List?) ?? const []) '$id'],
    );
  }

  /// Dio throws for 4xx/5xx and network problems.
  factory ApiError.fromDio(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.connectionError:
        return noInternet;
      default:
        final body = e.response?.data;
        if (body is Map<String, dynamic> && body['message'] != null) {
          return ApiError.fromJson(body);
        }
        return somethingWrong;
    }
  }
}
