import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/app_constants.dart' show AppConstants;
import '../../../../core/error/api_error.dart';
import '../../../../core/network/api_call.dart';
import '../../../../core/utils/either.dart';
import '../../../auth/provider/auth_provider.dart';
import '../../data/mock_circle_repo.dart';
import '../../models/circle_person.dart';
import '../services/circle_service.dart';

/// REPO = what the app needs from the circle API. Never throws:
///   Either.left(model) on success, Either.right(ApiError) on error.
///
/// Two implementations:
/// - [ApiCircleRepo]  real API (via [CircleService])
/// - [MockCircleRepo] in-memory data until the API is ready
/// Switch with AppConstants.mockCircleApi.
/// "Sync contacts" is in ContactsRepo, follow / requests / blocks in
/// FollowRepo, invite in InviteRepo, groups in GroupRepo (all real API).
abstract class CircleRepo {
  /// "Username or phone number" search.
  Future<Either<List<CirclePerson>, ApiError>> searchUsers(String query);

  /// Home "Your circle" card + whether step 2 is done.
  Future<Either<CircleSummary, ApiError>> getSummary();

  /// "Swipe to enter CardCircle".
  Future<Either<bool, ApiError>> completeSetup();
}

class ApiCircleRepo implements CircleRepo {
  ApiCircleRepo(this._service);
  final CircleService _service;

  @override
  Future<Either<List<CirclePerson>, ApiError>> searchUsers(String query) =>
      apiCall(
        () => _service.searchUsers(query),
        // data: { "users": [...] } or { "data": [...] }
        (json) {
          final data = dataOf(json);
          final list = data['users'] is List
              ? listOf(data, 'users')
              : listOf(data, 'data');
          return list.map(CirclePerson.fromJson).toList();
        },
      );

  @override
  Future<Either<CircleSummary, ApiError>> getSummary() => apiCall(
    _service.getSummary,
    (json) => CircleSummary.fromJson(dataOf(json)),
  );

  @override
  Future<Either<bool, ApiError>> completeSetup() =>
      apiCall(_service.completeSetup, (_) => true);
}

final circleRepoProvider = Provider<CircleRepo>((ref) {
  if (AppConstants.mockCircleApi) {
    // The mock keeps "set up" in memory: a fresh one per signed-in user, so
    // the next account after a logout doesn't inherit step 2 as done.
    ref.watch(authProvider.select((s) => s.user?.id));
    return MockCircleRepo(api: ApiCircleRepo(ref.read(circleServiceProvider)));
  }
  return ApiCircleRepo(ref.read(circleServiceProvider));
});
