import 'package:cardcircleclient/core/error/api_error.dart';
import 'package:cardcircleclient/core/utils/either.dart';
import 'package:cardcircleclient/features/auth/domain/repo/auth_repo.dart';
import 'package:cardcircleclient/features/auth/models/user_model.dart';
import 'package:cardcircleclient/features/auth/provider/auth_provider.dart';
import 'package:cardcircleclient/features/config/domain/repo/config_repo.dart';
import 'package:cardcircleclient/features/config/models/app_config.dart';
import 'package:cardcircleclient/features/config/provider/config_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// Fake repo: pretends a session is (or isn't) saved on the device.
class FakeAuthRepo implements AuthRepo {
  FakeAuthRepo({required this.session, required this.profileDone, this.me});
  final bool session;
  final bool profileDone;
  final Either<UserModel, ApiError>? me;

  @override
  Future<bool> hasSession() async => session;
  @override
  Future<bool> isProfileComplete() async => profileDone;
  @override
  Future<Either<UserModel, ApiError>> getMe() async =>
      me ?? Either.right(ApiError.noInternet);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Fake GET /config. null -> the call fails (e.g. no internet).
class FakeConfigRepo implements ConfigRepo {
  FakeConfigRepo([this.json]);
  final Map<String, dynamic>? json;

  @override
  Future<Either<AppConfig, ApiError>> getConfig() async => json == null
      ? Either.right(ApiError.noInternet)
      : Either.left(AppConfig.fromJson(json!));

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Installed version in tests = AppConstants.appVersion (no native channel).
Map<String, dynamic> configJson({
  required bool force,
  String version = '99.0.0+1',
}) => {
  'success': true,
  'data': {
    'android_version': version,
    'ios_version': version,
    'terms_condition_version': '2.0.0',
    'policy_version': '3.0.0',
    'is_force_update': force,
  },
};

late ProviderContainer container;

Future<AuthState> startApp(FakeAuthRepo repo, {FakeConfigRepo? config}) async {
  container = ProviderContainer(
    overrides: [
      authRepoProvider.overrideWithValue(repo),
      configRepoProvider.overrideWithValue(config ?? FakeConfigRepo()),
    ],
  );
  addTearDown(container.dispose);
  final sub = container.listen(authProvider, (_, _) {});
  addTearDown(sub.close);
  // Wait for GET /config + session restore (+ /me) to finish.
  for (var i = 0; i < 100; i++) {
    if (container.read(authProvider).status != AuthStatus.checking) break;
    await Future<void>.delayed(const Duration(milliseconds: 5));
  }
  await Future<void>.delayed(Duration.zero); // let loadUser() land
  return container.read(authProvider);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized(); // native channel in DeviceInfo

  test('saved session + profile done -> dashboard, even offline', () async {
    final state = await startApp(
      FakeAuthRepo(session: true, profileDone: true),
    );
    expect(state.status, AuthStatus.loggedIn);
  });

  test('saved session + profile done -> loads user from /me', () async {
    final state = await startApp(
      FakeAuthRepo(
        session: true,
        profileDone: true,
        me: Either.left(
          const UserModel(message: '', id: '1', username: 'a', name: 'Aarav'),
        ),
      ),
    );
    expect(state.status, AuthStatus.loggedIn);
    expect(state.user?.name, 'Aarav');
  });

  test('saved session but profile not created -> create profile', () async {
    final state = await startApp(
      FakeAuthRepo(session: true, profileDone: false),
    );
    expect(state.status, AuthStatus.needsProfile);
  });

  test('no saved session -> login', () async {
    final state = await startApp(
      FakeAuthRepo(session: false, profileDone: false),
    );
    expect(state.status, AuthStatus.loggedOut);
  });

  test(
    'force update + outdated version -> force update, session not read',
    () async {
      final state = await startApp(
        FakeAuthRepo(session: true, profileDone: true),
        config: FakeConfigRepo(configJson(force: true)),
      );
      expect(state.status, AuthStatus.forceUpdate);
    },
  );

  test('force update flag but already on latest -> normal flow', () async {
    final state = await startApp(
      FakeAuthRepo(session: true, profileDone: true),
      config: FakeConfigRepo(configJson(force: true, version: '0.0.1+1')),
    );
    expect(state.status, AuthStatus.loggedIn);
  });

  test('newer version but not forced -> normal flow', () async {
    final state = await startApp(
      FakeAuthRepo(session: false, profileDone: false),
      config: FakeConfigRepo(configJson(force: false)),
    );
    expect(state.status, AuthStatus.loggedOut);
    expect(container.read(configProvider).isUpdateAvailable, isTrue);
  });

  test(
    'consent versions come from config, bundled ones if it failed',
    () async {
      await startApp(
        FakeAuthRepo(session: false, profileDone: false),
        config: FakeConfigRepo(configJson(force: false)),
      );
      expect(container.read(configProvider).termsVersion, '2.0.0');
      expect(container.read(configProvider).privacyVersion, '3.0.0');

      await startApp(FakeAuthRepo(session: false, profileDone: false));
      expect(container.read(configProvider).termsVersion, '1');
    },
  );
}
