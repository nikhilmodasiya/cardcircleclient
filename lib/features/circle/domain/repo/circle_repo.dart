import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/app_constants.dart' show AppConstants;
import '../../../../core/error/api_error.dart';
import '../../../../core/network/api_call.dart';
import '../../../../core/utils/either.dart';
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
abstract class CircleRepo {
  /// Which contacts are on CardCircle ("Sync contacts").
  Future<Either<ContactMatches, ApiError>> matchContacts(
    List<PhoneContact> contacts,
  );

  /// "Username or phone number" search.
  Future<Either<List<CirclePerson>, ApiError>> searchUsers(String query);

  Future<Either<bool, ApiError>> sendFollowRequest(String userId);
  Future<Either<bool, ApiError>> cancelFollowRequest(String userId);

  /// Home "Your circle" card + whether step 2 is done.
  Future<Either<CircleSummary, ApiError>> getSummary();

  /// "Swipe to enter CardCircle".
  Future<Either<bool, ApiError>> completeSetup();

  /// Link shared by "Invite with a link" / "Invite".
  Future<Either<String, ApiError>> getInviteLink();
}

class ApiCircleRepo implements CircleRepo {
  ApiCircleRepo(this._service);
  final CircleService _service;

  @override
  Future<Either<ContactMatches, ApiError>> matchContacts(
    List<PhoneContact> contacts,
  ) => apiCall(
    () => _service.matchContacts(contacts.map((c) => c.toJson()).toList()),
    (json) => ContactMatches.fromJson(dataOf(json)),
  );

  @override
  Future<Either<List<CirclePerson>, ApiError>> searchUsers(String query) =>
      apiCall(
        () => _service.searchUsers(query),
        (json) =>
            listOf(dataOf(json), 'users').map(CirclePerson.fromJson).toList(),
      );

  @override
  Future<Either<bool, ApiError>> sendFollowRequest(String userId) =>
      apiCall(() => _service.sendFollowRequest(userId), (_) => true);

  @override
  Future<Either<bool, ApiError>> cancelFollowRequest(String userId) =>
      apiCall(() => _service.cancelFollowRequest(userId), (_) => true);

  @override
  Future<Either<CircleSummary, ApiError>> getSummary() => apiCall(
    _service.getSummary,
    (json) => CircleSummary.fromJson(dataOf(json)),
  );

  @override
  Future<Either<bool, ApiError>> completeSetup() =>
      apiCall(_service.completeSetup, (_) => true);

  @override
  Future<Either<String, ApiError>> getInviteLink() => apiCall(
    _service.getInviteLink,
    (json) => dataOf(json)['url']?.toString() ?? '',
  );
}

final circleRepoProvider = Provider<CircleRepo>((ref) {
  if (AppConstants.mockCircleApi) return MockCircleRepo();
  return ApiCircleRepo(ref.read(circleServiceProvider));
});
