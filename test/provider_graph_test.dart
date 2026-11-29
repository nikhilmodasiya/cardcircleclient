import 'package:cardcircleclient/app/router.dart';
import 'package:cardcircleclient/core/network/auth_interceptor.dart';
import 'package:cardcircleclient/core/network/dio_provider.dart';
import 'package:cardcircleclient/core/security/token_storage.dart';
import 'package:cardcircleclient/features/auth/domain/repo/auth_repo.dart';
import 'package:cardcircleclient/features/auth/models/auth_tokens.dart';
import 'package:cardcircleclient/features/auth/provider/auth_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

/// In-memory storage so the test doesn't need the Keychain.
class MemoryTokenStorage extends TokenStorage {
  MemoryTokenStorage() : super(const FlutterSecureStorage());
  String? access = 'a';
  String? refresh = 'r';
  bool profile = true;

  @override
  Future<String?> get accessToken async => access;
  @override
  Future<String?> get refreshToken async => refresh;
  @override
  Future<bool> get isProfileComplete async => profile;
  @override
  Future<void> saveProfileComplete(bool value) async => profile = value;
  @override
  Future<void> save(AuthTokens t) async {
    access = t.accessToken;
    refresh = t.refreshToken;
  }

  @override
  Future<void> clear() async => access = refresh = null;
}

void main() {
  test(
    'router + auth + dio: no circular dependency on session expiry',
    () async {
      final storage = MemoryTokenStorage();
      final container = ProviderContainer(
        overrides: [tokenStorageProvider.overrideWithValue(storage)],
      );
      addTearDown(container.dispose);

      // Build everything the real app builds.
      container.read(routerProvider);
      container.read(authRepoProvider);
      final dio = container.read(dioProvider);
      await Future<void>.delayed(const Duration(milliseconds: 50));

      // Simulate the server rejecting the refresh token.
      final interceptor = dio.interceptors.whereType<AuthInterceptor>().single;
      interceptor.onSessionExpired();
      await Future<void>.delayed(const Duration(milliseconds: 50));

      expect(container.read(authProvider).status, AuthStatus.loggedOut);
      expect(storage.access, isNull);
    },
  );
}
