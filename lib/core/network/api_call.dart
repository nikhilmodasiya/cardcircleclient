import 'package:dio/dio.dart';

import '../error/api_error.dart';
import '../utils/either.dart';
import 'response_handler.dart';

/// Runs a service call, checks "success" and parses the JSON.
/// Never throws:
///   Either.left(model)      on success
///   Either.right(ApiError)  on error (show error.message)
Future<Either<T, ApiError>> apiCall<T>(
  Future<Map<String, dynamic>> Function() call,
  T Function(Map<String, dynamic> json) parse,
) async {
  try {
    final result = responseHandler(await call());
    if (result.isRight) return Either.right(result.getRight());
    return Either.left(parse(result.getLeft()));
  } on DioException catch (e) {
    return Either.right(ApiError.fromDio(e));
  } catch (_) {
    return Either.right(ApiError.somethingWrong);
  }
}

/// `json['data']` as a map ({} when missing).
Map<String, dynamic> dataOf(Map<String, dynamic> json) =>
    (json['data'] as Map?)?.cast<String, dynamic>() ?? {};

/// `json[key]` as a list of maps ([] when missing).
List<Map<String, dynamic>> listOf(Map<String, dynamic> json, String key) =>
    ((json[key] as List?) ?? const [])
        .whereType<Map>()
        .map((e) => e.cast<String, dynamic>())
        .toList();
