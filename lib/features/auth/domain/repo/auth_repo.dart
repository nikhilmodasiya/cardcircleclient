import 'dart:typed_data' show Uint8List;

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/app_constants.dart' show AppConstants;
import '../../../../core/error/api_error.dart';
import '../../../../core/network/response_handler.dart';
import '../../../../core/security/token_storage.dart';
import '../../../../core/utils/device_info.dart';
import '../../../../core/utils/either.dart';
import '../../models/delete_account_response.dart';
import '../../models/otp_challenge.dart';
import '../../models/user_model.dart';
import '../../models/username_check.dart';
import '../../models/verify_response.dart';
import '../services/auth_service.dart';

/// REPO = calls the service, checks "success", converts JSON -> model,
/// saves/clears the session and catches every error. It never throws:
///   Either.left(model)      on success
///   Either.right(ApiError)  error (show error.message)
class AuthRepo {
  AuthRepo(this._service, this._storage);
  final AuthService _service;
  final TokenStorage _storage;

  // ---------------- OTP ----------------

  Future<Either<OtpChallenge, ApiError>> sendOtp({required String mobile}) {
    return _handle(
      () => _service.sendOtp(phone: '${AppConstants.indiaDialCode}$mobile'),
      OtpChallenge.fromJson,
    );
  }

  Future<Either<OtpChallenge, ApiError>> resendOtp({
    required String challengeId,
  }) {
    return _handle(
      () => _service.resendOtp(challengeId: challengeId),
      OtpChallenge.fromJson,
    );
  }

  Future<Either<VerifyResponse, ApiError>> verifyOtp({
    required String challengeId,
    required String code,
    required String termsVersion, // from GET /config
    required String privacyVersion,
  }) async {
    final installId = await _storage.installId();
    final device = await DeviceInfo.toJson(installId: installId);
    final result = await _handle(
      () => _service.verifyOtp(
        challengeId: challengeId,
        code: code,
        device: device,
        consents: [
          {'kind': 'terms', 'version': termsVersion},
          {'kind': 'privacy', 'version': privacyVersion},
        ],
      ),
      VerifyResponse.fromJson,
    );
    // Logged in -> save the session so it survives app restarts.
    if (result.isLeft) {
      final verify = result.getLeft();
      await _storage.save(verify.tokens);
      await _storage.saveProfileComplete(!verify.isNew);
    }
    return result;
  }

  // ---------------- Profile ----------------

  Future<Either<UserModel, ApiError>> getMe() async {
    final result = await _handle(_service.getMe, UserModel.fromJson);
    if (result.isLeft) {
      await _storage.saveProfileComplete(result.getLeft().isProfileComplete);
    }
    return result;
  }

  Future<Either<UserModel, ApiError>> updateMe({
    required String username,
    required String name,
    String? email,
    required String dob,
  }) async {
    final result = await _handle(
      () => _service.updateMe(
        username: username,
        name: name,
        email: email,
        dob: dob,
      ),
      UserModel.fromJson,
    );
    if (result.isLeft) await _storage.saveProfileComplete(true);
    return result;
  }

  Future<Either<UsernameCheck, ApiError>> checkUsername({
    required String username,
    String? name,
  }) {
    return _handle(
      () => _service.checkUsername(username: username, name: name),
      UsernameCheck.fromJson,
    );
  }

  /// Upload a new profile photo. Returns the updated user (new photoUrl).
  Future<Either<UserModel, ApiError>> uploadPhoto({
    required Uint8List bytes,
    required String contentType,
  }) {
    return _handle(
      () => _service.uploadPhoto(bytes: bytes, contentType: contentType),
      UserModel.fromJson,
    );
  }

  /// Remove the profile photo. Returns the updated user (photoUrl = null).
  Future<Either<UserModel, ApiError>> deletePhoto() {
    return _handle(_service.deletePhoto, UserModel.fromJson);
  }

  // ---------------- Session ----------------

  /// Saved session on this device (no network needed).
  Future<bool> hasSession() async => (await _storage.accessToken) != null;
  Future<bool> isProfileComplete() => _storage.isProfileComplete;

  /// Tell the server, then ALWAYS clear the device session
  /// (even if the API fails, e.g. no internet or session already ended).
  Future<void> logout() async {
    await _handle(_service.logout, (json) => json);
    await _storage.clear();
  }

  /// Device-only logout. Used when the server already ended the session.
  Future<void> clearSession() => _storage.clear();

  Future<Either<DeleteAccountResponse, ApiError>> deleteAccount() async {
    final result = await _handle(
      _service.deleteAccount,
      DeleteAccountResponse.fromJson,
    );
    if (result.isLeft) await _storage.clear();
    return result;
  }

  /// Same steps for every API:
  /// call -> check success -> parse model, or return the ApiError.
  Future<Either<T, ApiError>> _handle<T>(
    Future<Map<String, dynamic>> Function() call,
    T Function(Map<String, dynamic> json) parse,
  ) async {
    try {
      final json = await call();
      final result = responseHandler(json);
      if (result.isRight) return Either.right(result.getRight());
      return Either.left(parse(result.getLeft()));
    } on DioException catch (e) {
      return Either.right(ApiError.fromDio(e)); // 4xx message, no internet...
    } catch (_) {
      return Either.right(ApiError.somethingWrong);
    }
  }
}

final authRepoProvider = Provider<AuthRepo>((ref) {
  return AuthRepo(
    ref.read(authServiceProvider),
    ref.read(tokenStorageProvider),
  );
});
