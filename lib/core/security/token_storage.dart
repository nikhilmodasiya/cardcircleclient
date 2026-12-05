import 'dart:convert' show base64Url, jsonDecode, jsonEncode;
import 'dart:math' show Random;

import 'package:flutter/foundation.dart' show debugPrint;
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
  static const _contactsTokenKey = 'contacts_sync_token';
  static const _contactsPhonesKey = 'contacts_synced_phones';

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

  /// Contacts sync: the server's `syncToken` and the numbers it has (for the
  /// next delta). Belongs to this login, so [clear] removes it too.
  Future<String?> get contactsSyncToken =>
      _storage.read(key: _contactsTokenKey);

  Future<Set<String>> get contactsSyncedPhones async {
    final saved = await _storage.read(key: _contactsPhonesKey);
    if (saved == null || saved.isEmpty) return {};
    return (jsonDecode(saved) as List).cast<String>().toSet();
  }

  Future<void> saveContactsSync(String token, Set<String> phones) async {
    await _storage.write(key: _contactsTokenKey, value: token);
    await _storage.write(
      key: _contactsPhonesKey,
      value: jsonEncode([...phones]),
    );
  }

  Future<void> clearContactsSync() async {
    await _storage.delete(key: _contactsTokenKey);
    await _storage.delete(key: _contactsPhonesKey);
  }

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

  /// Never throws: logout must reach the login screen even when the
  /// Keychain fails (e.g. -25291 "No keychain is available" on a full disk).
  /// A key that couldn't be deleted is caught later: its token is already
  /// revoked on the server, so the next call fails to refresh -> login.
  Future<void> clear() async {
    for (final key in [
      _accessKey,
      _refreshKey,
      _profileCompleteKey,
      _contactsTokenKey,
      _contactsPhonesKey,
    ]) {
      try {
        await _storage.delete(key: key);
      } catch (e) {
        debugPrint('TokenStorage.clear: could not delete $key: $e');
      }
    }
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
