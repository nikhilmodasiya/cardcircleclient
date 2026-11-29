import 'package:cardcircleclient/core/error/api_error.dart';
import 'package:cardcircleclient/core/utils/either.dart';
import 'package:cardcircleclient/features/auth/domain/repo/auth_repo.dart';
import 'package:cardcircleclient/features/auth/models/user_model.dart';
import 'package:cardcircleclient/features/auth/provider/auth_provider.dart';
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

Future<AuthState> startApp(FakeAuthRepo repo) async {
  final container = ProviderContainer(
    overrides: [authRepoProvider.overrideWithValue(repo)],
  );
  addTearDown(container.dispose);
  final sub = container.listen(authProvider, (_, _) {});
  addTearDown(sub.close);
  await Future<void>.delayed(Duration.zero);
  await Future<void>.delayed(Duration.zero);
  return container.read(authProvider);
}

void main() {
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
}
