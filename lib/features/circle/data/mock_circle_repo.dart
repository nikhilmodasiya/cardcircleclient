import '../../../app/app_constants.dart' show AppConstants;
import '../../../core/error/api_error.dart';
import '../../../core/utils/either.dart';
import '../domain/repo/circle_repo.dart';
import '../models/circle_person.dart';
import 'mock_people.dart';

/// In-memory [CircleRepo] until the circle API is ready.
/// Delete this file (and mock_people.dart) once AppConstants.mockCircleApi
/// is false for good.
class MockCircleRepo implements CircleRepo {
  MockCircleRepo({this.api});

  /// Real API for calls that are live (user search). Null -> mock people.
  final CircleRepo? api;

  bool _isSetUp = false;

  Future<void> _delay() => Future<void>.delayed(AppConstants.mockDelay);

  @override
  Future<Either<List<CirclePerson>, ApiError>> searchUsers(String query) async {
    if (api != null) return api!.searchUsers(query); // GET /users/search
    await _delay();
    final users = [...MockPeople.onApp, ...MockPeople.directory];
    return Either.left(users.where((p) => p.matches(query)).toList());
  }

  @override
  Future<Either<CircleSummary, ApiError>> getSummary() async {
    await _delay();
    if (!_isSetUp) return Either.left(const CircleSummary());
    return Either.left(
      CircleSummary(
        isSetUp: true,
        friends: MockPeople.friends,
        // Request counts come from the real follow API (CircleNotifier).
      ),
    );
  }

  @override
  Future<Either<bool, ApiError>> completeSetup() async {
    await _delay();
    _isSetUp = true;
    return Either.left(true);
  }
}
