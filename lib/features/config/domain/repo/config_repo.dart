import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/api_error.dart';
import '../../../../core/network/response_handler.dart';
import '../../../../core/utils/either.dart';
import '../../models/app_config.dart';
import '../services/config_service.dart';

/// REPO = calls the service, checks "success", converts JSON -> model.
/// Never throws: Either.left(AppConfig) or Either.right(ApiError).
class ConfigRepo {
  ConfigRepo(this._service);
  final ConfigService _service;

  Future<Either<AppConfig, ApiError>> getConfig() async {
    try {
      final result = responseHandler(await _service.getConfig());
      if (result.isRight) return Either.right(result.getRight());
      return Either.left(AppConfig.fromJson(result.getLeft()));
    } on DioException catch (e) {
      return Either.right(ApiError.fromDio(e));
    } catch (_) {
      return Either.right(ApiError.somethingWrong);
    }
  }
}

final configRepoProvider = Provider<ConfigRepo>((ref) {
  return ConfigRepo(ref.read(configServiceProvider));
});
