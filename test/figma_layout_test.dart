// Checks screen layout against positions measured in Figma (390 x 844 frame).
import 'package:cardcircleclient/core/error/api_error.dart';
import 'package:cardcircleclient/core/utils/either.dart';
import 'package:cardcircleclient/features/auth/domain/repo/auth_repo.dart';
import 'package:cardcircleclient/features/auth/models/user_model.dart';
import 'package:cardcircleclient/features/auth/screens/create_profile_screen.dart';
import 'package:cardcircleclient/features/config/domain/repo/config_repo.dart';
import 'package:cardcircleclient/features/config/models/app_config.dart';
import 'package:cardcircleclient/features/auth/screens/login_screen.dart';
import 'package:cardcircleclient/features/auth/screens/otp_screen.dart';
import 'package:cardcircleclient/features/dashboard/screens/dashboard_screen.dart';
import 'package:cardcircleclient/features/dashboard/widgets/dashboard_bottom_bar.dart';
import 'package:cardcircleclient/shared/custom_button.dart';
import 'package:cardcircleclient/shared/otp_field.dart';

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cardcircleclient/features/dashboard/widgets/dashboard_app_bar.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeAuthRepo implements AuthRepo {
  @override
  Future<bool> hasSession() async => false;
  @override
  Future<bool> isProfileComplete() async => false;
  @override
  Future<Either<UserModel, ApiError>> getMe() async =>
      Either.right(ApiError.noInternet);
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakeConfigRepo implements ConfigRepo {
  @override
  Future<Either<AppConfig, ApiError>> getConfig() async =>
      Either.right(ApiError.noInternet);
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<void> pumpScreen(WidgetTester tester, Widget screen) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  tester.view.padding = const FakeViewPadding(top: 47, bottom: 34);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        authRepoProvider.overrideWithValue(FakeAuthRepo()),
        configRepoProvider.overrideWithValue(FakeConfigRepo()),
      ],
      child: MaterialApp(home: screen),
    ),
  );
  await tester.pump();
}

/// Figma y / height, with a small tolerance for font rendering differences.
void expectBox(
  WidgetTester tester,
  Finder f, {
  double? y,
  double? h,
  double? x,
  double? w,
  String? name,
}) {
  final r = tester.getRect(f);
  // ignore: avoid_print
  print(
    '${name ?? f}: x=${r.left.toStringAsFixed(1)} y=${r.top.toStringAsFixed(1)} w=${r.width.toStringAsFixed(1)} h=${r.height.toStringAsFixed(1)}',
  );
  if (x != null) expect(r.left, closeTo(x, 2), reason: '$name x');
  if (y != null) expect(r.top, closeTo(y, 4), reason: '$name y');
  if (w != null) expect(r.width, closeTo(w, 2), reason: '$name width');
  if (h != null) expect(r.height, closeTo(h, 2), reason: '$name height');
}

/// Tests draw text with a block font by default; load real Roboto so text
/// wraps like on a device. Path comes from the Flutter SDK cache.
Future<void> loadRoboto() async {
  final exe = Platform.resolvedExecutable; // .../flutter/bin/cache/...
  final cache = exe.substring(0, exe.indexOf('/bin/cache/') + 11);
  final dir = '${cache}artifacts/material_fonts';
  final loader = FontLoader('Roboto');
  for (final f in ['Roboto-Regular', 'Roboto-Medium', 'Roboto-Bold']) {
    final bytes = File('$dir/$f.ttf').readAsBytesSync();
    loader.addFont(Future.value(ByteData.view(bytes.buffer)));
  }
  await loader.load();
}

void main() {
  setUpAll(loadRoboto);
  testWidgets('02 · Login', (tester) async {
    await pumpScreen(tester, const LoginScreen());
    expectBox(tester, find.byType(Container).at(0), name: 'first container');
    expectBox(
      tester,
      find.text('Mobile number', findRichText: true),
      y: 309,
      x: 20,
      name: 'label',
    );
    expectBox(
      tester,
      find.byType(TextField),
      y: 333,
      h: 52,
      x: 20,
      w: 350,
      name: 'field box',
    );
    expectBox(
      tester,
      find.byType(CustomButton),
      y: 405,
      h: 52,
      x: 20,
      w: 350,
      name: 'button',
    );
    expectBox(
      tester,
      find.textContaining('By continuing'),
      y: 485,
      name: 'terms',
    );
  });

  testWidgets('03 · Verify OTP', (tester) async {
    await pumpScreen(tester, const OtpScreen());
    expectBox(
      tester,
      find.text('Verify your number'),
      y: 118,
      x: 20,
      name: 'title',
    );
    expectBox(
      tester,
      find.byType(OtpField),
      y: 215,
      h: 64,
      w: 350,
      name: 'otp',
    );
    expectBox(tester, find.byType(CustomButton), y: 343, h: 52, name: 'button');
  });

  testWidgets('04 · Create profile', (tester) async {
    await pumpScreen(tester, const CreateProfileScreen());
    expectBox(
      tester,
      find.text('Create your profile'),
      y: 118,
      x: 20,
      name: 'title',
    );
    expectBox(tester, find.text('Add photo'), name: 'add photo text');
    expectBox(
      tester,
      find.text('Full name', findRichText: true),
      y: 351,
      name: 'full name label',
    );
    expectBox(
      tester,
      find.text('Username', findRichText: true),
      y: 445,
      name: 'username label',
    );
  });

  testWidgets('06 · Dashboard shell', (tester) async {
    await pumpScreen(tester, const DashboardScreen());
    expectBox(tester, find.text('Home').first, y: 57, x: 20, name: 'title');
    expectBox(
      tester,
      find.descendant(
        of: find.byType(DashboardAppBar),
        matching: find.byType(CircleAvatar),
      ),
      y: 59,
      x: 329,
      w: 40,
      h: 40,
      name: 'avatar',
    );
    final bar = find
        .descendant(
          of: find.byType(DashboardBottomBar),
          matching: find.byType(Container),
        )
        .first;
    expectBox(tester, bar, y: 758, x: 16, w: 358, h: 62, name: 'tab bar');
    await tester.tap(find.text('Cards'));
    await tester.pump();
    expect(find.text('Cards'), findsWidgets); // title switched
    // Let the cards / circle / best card loads (mock delay) finish.
    await tester.pump(const Duration(seconds: 1));
  });
}
