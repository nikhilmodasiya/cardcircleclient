import '../error/api_error.dart';
import '../utils/either.dart';

/// Backend shape: `{ "success": true/false, "message": "...", "data": {...} }`
/// success true  -> Either.left(full json)
/// success false -> Either.right(ApiError)
Either<Map<String, dynamic>, ApiError> responseHandler(
  Map<String, dynamic> json,
) {
  try {
    if (json['success'] == true) return Either.left(json);
    return Either.right(ApiError.fromJson(json));
  } catch (_) {
    return Either.right(ApiError.somethingWrong);
  }
}
