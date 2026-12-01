import '../../../app/app_constants.dart' show AppConstants;
import '../../../core/error/api_error.dart';
import '../../../core/utils/either.dart';
import '../../../core/utils/phone_utils.dart';
import '../domain/repo/circle_repo.dart';
import '../models/circle_person.dart';
import 'mock_people.dart';

/// In-memory [CircleRepo] until the circle API is ready.
/// Delete this file (and mock_people.dart) once AppConstants.mockCircleApi
/// is false for good.
class MockCircleRepo implements CircleRepo {
  final _requested = <String>{};
  bool _isSetUp = false;

  Future<void> _delay() => Future<void>.delayed(AppConstants.mockDelay);

  CirclePerson _withStatus(CirclePerson p) => CirclePerson(
    id: p.id,
    name: p.name,
    username: p.username,
    phone: p.phone,
    photoUrl: p.photoUrl,
    color: p.color,
    followStatus: _requested.contains(p.id)
        ? FollowStatus.requested
        : FollowStatus.none,
  );

  @override
  Future<Either<ContactMatches, ApiError>> matchContacts(
    List<PhoneContact> contacts,
  ) async {
    await _delay();
    // No matching without the API: every real contact is "not on CardCircle
    // yet" (Invite). Fake app users are still found by search.
    return Either.left(
      ContactMatches(
        notOnApp: [
          for (final c in contacts)
            CirclePerson(
              id: c.phone,
              name: c.name,
              phone: PhoneUtils.format(c.phone),
            ),
        ],
      ),
    );
  }

  @override
  Future<Either<List<CirclePerson>, ApiError>> searchUsers(String query) async {
    await _delay();
    final users = [...MockPeople.onApp, ...MockPeople.directory];
    return Either.left(
      users.where((p) => p.matches(query)).map(_withStatus).toList(),
    );
  }

  @override
  Future<Either<bool, ApiError>> sendFollowRequest(String userId) async {
    await _delay();
    _requested.add(userId);
    return Either.left(true);
  }

  @override
  Future<Either<bool, ApiError>> cancelFollowRequest(String userId) async {
    await _delay();
    _requested.remove(userId);
    return Either.left(true);
  }

  @override
  Future<Either<CircleSummary, ApiError>> getSummary() async {
    await _delay();
    if (!_isSetUp) return Either.left(const CircleSummary());
    return Either.left(
      CircleSummary(
        isSetUp: true,
        friends: MockPeople.friends,
        pendingRequests: _requested.length,
        incomingRequests: MockPeople.incomingRequests,
      ),
    );
  }

  @override
  Future<Either<bool, ApiError>> completeSetup() async {
    await _delay();
    _isSetUp = true;
    return Either.left(true);
  }

  @override
  Future<Either<String, ApiError>> getInviteLink() async =>
      Either.left(MockPeople.inviteLink);
}
