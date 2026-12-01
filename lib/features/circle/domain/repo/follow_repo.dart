import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/api_error.dart';
import '../../../../core/network/api_call.dart';
import '../../../../core/utils/either.dart';
import '../../models/circle_person.dart';
import '../../models/follow.dart';
import '../services/follow_service.dart';

/// REPO for following people and answering follow requests. Never throws.
abstract class FollowRepo {
  /// Ask to follow. Returns the new status (usually [FollowStatus.requested]).
  Future<Either<FollowStatus, ApiError>> follow(String userId);

  /// Unfollow, or cancel a request the user sent.
  Future<Either<bool, ApiError>> unfollow(String userId);

  Future<Either<FollowPage<FollowRequest>, ApiError>> getRequests(
    FollowDirection direction, {
    String? cursor,
  });

  /// Accept and choose which of the user's cards they see ([cardIds] =
  /// [CreditCard.id]s from the wallet).
  Future<Either<bool, ApiError>> accept(
    String userId, {
    required List<String> cardIds,
    String newCardPolicy = NewCardPolicy.ask,
  });

  Future<Either<bool, ApiError>> decline(String userId);

  /// Change which of the user's cards a follower sees.
  Future<Either<bool, ApiError>> updateSharedCards(
    String userId, {
    required List<String> cardIds,
    String newCardPolicy = NewCardPolicy.ask,
  });

  Future<Either<FollowPage<Follower>, ApiError>> getFollowers({String? cursor});

  Future<Either<FollowPage<FollowedUser>, ApiError>> getFollowing({
    String? cursor,
  });
}

class ApiFollowRepo implements FollowRepo {
  ApiFollowRepo(this._service);
  final FollowService _service;

  @override
  Future<Either<FollowStatus, ApiError>> follow(String userId) => apiCall(
    () => _service.follow(userId),
    (json) => FollowStatus.fromKey(dataOf(json)['followStatus']),
  );

  @override
  Future<Either<bool, ApiError>> unfollow(String userId) =>
      apiCall(() => _service.unfollow(userId), (_) => true);

  @override
  Future<Either<FollowPage<FollowRequest>, ApiError>> getRequests(
    FollowDirection direction, {
    String? cursor,
  }) => apiCall(
    () => _service.getRequests(direction: direction.name, cursor: cursor),
    (json) => FollowPage.fromJson(dataOf(json), FollowRequest.fromJson),
  );

  @override
  Future<Either<bool, ApiError>> accept(
    String userId, {
    required List<String> cardIds,
    String newCardPolicy = NewCardPolicy.ask,
  }) => apiCall(
    () => _service.accept(
      userId,
      cardIds: _intIds(cardIds),
      newCardPolicy: newCardPolicy,
    ),
    (_) => true,
  );

  @override
  Future<Either<bool, ApiError>> decline(String userId) =>
      apiCall(() => _service.decline(userId), (_) => true);

  @override
  Future<Either<bool, ApiError>> updateSharedCards(
    String userId, {
    required List<String> cardIds,
    String newCardPolicy = NewCardPolicy.ask,
  }) => apiCall(
    () => _service.updateSharedCards(
      userId,
      cardIds: _intIds(cardIds),
      newCardPolicy: newCardPolicy,
    ),
    (_) => true,
  );

  @override
  Future<Either<FollowPage<Follower>, ApiError>> getFollowers({
    String? cursor,
  }) => apiCall(
    () => _service.getFollowers(cursor: cursor),
    (json) => FollowPage.fromJson(dataOf(json), Follower.fromJson),
  );

  @override
  Future<Either<FollowPage<FollowedUser>, ApiError>> getFollowing({
    String? cursor,
  }) => apiCall(
    () => _service.getFollowing(cursor: cursor),
    (json) => FollowPage.fromJson(dataOf(json), FollowedUser.fromJson),
  );
}

/// The API takes numeric card ids.
List<int> _intIds(List<String> ids) =>
    ids.map(int.tryParse).whereType<int>().toList();

final followRepoProvider = Provider<FollowRepo>((ref) {
  return ApiFollowRepo(ref.read(followServiceProvider));
});
