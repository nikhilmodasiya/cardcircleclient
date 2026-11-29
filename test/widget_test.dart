import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:cardcircleclient/core/error/api_error.dart';
import 'package:cardcircleclient/core/utils/either.dart';
import 'package:cardcircleclient/features/config/domain/repo/config_repo.dart';
import 'package:cardcircleclient/features/config/models/app_config.dart';
import 'package:cardcircleclient/main.dart';

class _OfflineConfigRepo implements ConfigRepo {
  @override
  Future<Either<AppConfig, ApiError>> getConfig() async =>
      Either.right(ApiError.noInternet);
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  testWidgets('App builds', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [configRepoProvider.overrideWithValue(_OfflineConfigRepo())],
        child: const MyApp(),
      ),
    );
    expect(find.byType(MyApp), findsOneWidget);
  });
}
