import 'package:cardcircleclient/core/error/api_error.dart';
import 'package:cardcircleclient/core/utils/either.dart';
import 'package:cardcircleclient/features/auth/domain/repo/auth_repo.dart';
import 'package:cardcircleclient/features/auth/models/username_check.dart';
import 'package:cardcircleclient/features/auth/provider/create_profile_provider.dart';
import 'package:cardcircleclient/shared/username_input_formatter.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// Fake repo: "aniketg" is taken, everything else is free.
class FakeAuthRepo implements AuthRepo {
  final calls = <String>[];

  @override
  Future<Either<UsernameCheck, ApiError>> checkUsername({
    required String username,
    String? name,
  }) async {
    calls.add(username);
    return Either.left(
      username == 'aniketg'
          ? const UsernameCheck(
              username: 'aniketg',
              available: false,
              reason: 'This username is taken',
              suggestions: ['aniket.godambe', 'aniketgodambe', 'aniket_g'],
            )
          : UsernameCheck(username: username, available: true),
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late FakeAuthRepo repo;
  late ProviderContainer container;
  late CreateProfileNotifier notifier;

  CreateProfileState state() => container.read(createProfileProvider);

  void type(String text) {
    notifier.usernameController.text = text;
    notifier.onUsernameChanged(text);
  }

  setUp(() {
    repo = FakeAuthRepo();
    container = ProviderContainer(
      overrides: [authRepoProvider.overrideWithValue(repo)],
    );
    container.listen(createProfileProvider, (_, _) {});
    notifier = container.read(createProfileProvider.notifier);
  });
  tearDown(() => container.dispose());

  // testWidgets gives fake time, so tester.pump(duration) moves the clock.
  testWidgets('fast typing -> ONE call, 1500 ms after the last key', (
    tester,
  ) async {
    type('ani');
    await tester.pump(const Duration(milliseconds: 500));
    type('anik');
    await tester.pump(const Duration(milliseconds: 500));
    type('aniketgo');

    await tester.pump(const Duration(milliseconds: 1499));
    expect(repo.calls, isEmpty);
    expect(state().usernameStatus, UsernameStatus.checking); // spinner

    await tester.pump(const Duration(milliseconds: 1));
    expect(repo.calls, ['aniketgo']);
    expect(state().usernameStatus, UsernameStatus.available);
  });

  testWidgets('taken -> red + reason + suggestions', (tester) async {
    type('aniketg');
    await tester.pump(const Duration(milliseconds: 1500));
    expect(state().usernameStatus, UsernameStatus.taken);
    expect(state().usernameError, 'This username is taken');
    // all suggestions are shown
    expect(state().suggestions, [
      'aniket.godambe',
      'aniketgodambe',
      'aniket_g',
    ]);
    expect(notifier.validateUsername('aniketg'), 'This username is taken');

    notifier.selectSuggestion('aniket.godambe'); // tap chip -> checks now
    await tester.pump();
    expect(notifier.usernameController.text, 'aniket.godambe');
    expect(state().usernameStatus, UsernameStatus.available);
    expect(state().suggestions, isEmpty);
  });

  testWidgets('invalid format -> no API call, no icon', (tester) async {
    type('ab');
    await tester.pump(const Duration(seconds: 2));
    expect(repo.calls, isEmpty);
    expect(state().usernameStatus, UsernameStatus.idle);
  });

  group('UsernameInputFormatter', () {
    TextEditingValue format(String text) =>
        UsernameInputFormatter().formatEditUpdate(
          TextEditingValue.empty,
          TextEditingValue(
            text: text,
            selection: TextSelection.collapsed(offset: text.length),
          ),
        );

    test('uppercase -> lowercase', () {
      expect(format('AniketG').text, 'aniketg');
    });
    test('keeps . and _, removes spaces, symbols, emoji', () {
      expect(format('Aniket.G_ 99@-😀').text, 'aniket.g_99');
    });
    test('cursor stays after the last allowed char', () {
      expect(format('Ab C').selection.baseOffset, 3);
    });
    test('validator: lowercase, numbers, . and _ only', () {
      expect(notifier.validateUsername('aniket.g'), isNull);
      expect(notifier.validateUsername('aniket_g'), isNull);
      expect(notifier.validateUsername('aniket-g'), isNotNull);
      expect(notifier.validateUsername('Aniket'), isNotNull);
      expect(notifier.validateUsername('ab'), isNotNull);
      expect(notifier.validateUsername('aniket99'), isNull);
    });
  });
}
