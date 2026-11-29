import 'dart:convert' show base64Url;
import 'dart:math' show Random;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../features/auth/models/auth_tokens.dart';

/// Session data lives ONLY in Keychain / Keystore. Never SharedPreferences.
/// It survives app restarts, so a logged-in user goes straight to the dashboard.
class TokenStorage {
  TokenStorage(this._storage);
  final FlutterSecureStorage _storage;

  static const _accessKey = 'access_token';
  static const _refreshKey = 'refresh_token';
  static const _installIdKey = 'install_id';
  static const _profileCompleteKey = 'profile_complete';

  Future<void> save(AuthTokens t) async {
    await _storage.write(key: _accessKey, value: t.accessToken);
    await _storage.write(key: _refreshKey, value: t.refreshToken);
  }

  Future<String?> get accessToken => _storage.read(key: _accessKey);
  Future<String?> get refreshToken => _storage.read(key: _refreshKey);

  /// Remembered so app start can open dashboard / create profile instantly,
  /// without waiting for the network.
  Future<void> saveProfileComplete(bool value) =>
      _storage.write(key: _profileCompleteKey, value: value.toString());

  Future<bool> get isProfileComplete async =>
      (await _storage.read(key: _profileCompleteKey)) == 'true';

  /// Random id created once per install. Sent as device.installId on verify.
  /// NOT removed on logout.
  Future<String> installId() async {
    final saved = await _storage.read(key: _installIdKey);
    if (saved != null) return saved;
    final random = Random.secure();
    final bytes = List<int>.generate(24, (_) => random.nextInt(256));
    final id = base64Url.encode(bytes); // 32 chars, e.g. Mym_jExBNBUP...
    await _storage.write(key: _installIdKey, value: id);
    return id;
  }

  Future<void> clear() async {
    await _storage.delete(key: _accessKey);
    await _storage.delete(key: _refreshKey);
    await _storage.delete(key: _profileCompleteKey);
  }
}

final tokenStorageProvider = Provider<TokenStorage>((ref) {
  return TokenStorage(
    const FlutterSecureStorage(
      aOptions: AndroidOptions(),
      iOptions: IOSOptions(
        accessibility: KeychainAccessibility.first_unlock_this_device,
      ),
    ),
  );
});
