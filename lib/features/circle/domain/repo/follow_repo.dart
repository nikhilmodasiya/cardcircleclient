import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/api_error.dart';
import '../../../../core/network/api_call.dart';
import '../../../../core/utils/either.dart';
import '../../../cards/models/credit_card.dart';
import '../../models/circle_person.dart';
import '../../models/follow.dart';
import '../services/follow_service.dart';

/// REPO for following, follow requests, followers (and what they see),
/// card audiences and blocks. Never throws.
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

  Future<Either<bool, ApiError>> removeFollower(String userId);

  /// Which of the user's cards one follower sees.
  Future<Either<FollowerSharing, ApiError>> getSharing(String userId);

  /// Change which of the user's cards a follower sees.
  Future<Either<bool, ApiError>> updateSharedCards(
    String userId, {
    required List<String> cardIds,
    String newCardPolicy = NewCardPolicy.ask,
  });

  /// Followers, each with whether they see card [cardId].
  Future<Either<List<CardAudienceMember>, ApiError>> getCardAudience(
    String cardId,
  );

  /// Exactly [userIds] see card [cardId]. Returns the new audience.
  Future<Either<List<CardAudienceMember>, ApiError>> setCardAudience(
    String cardId,
    List<String> userIds,
  );

  Future<Either<bool, ApiError>> block(String userId);

  Future<Either<bool, ApiError>> unblock(String userId);

  Future<Either<FollowPage<BlockedUser>, ApiError>> getBlocks({String? cursor});

  Future<Either<FollowPage<Follower>, ApiError>> getFollowers({String? cursor});

  Future<Either<FollowPage<FollowedUser>, ApiError>> getFollowing({
    String? cursor,
  });

  /// The cards [userId] (someone the user follows) shares with the user.
  Future<Either<List<CreditCard>, ApiError>> getUserCards(String userId);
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
  Future<Either<bool, ApiError>> removeFollower(String userId) =>
      apiCall(() => _service.removeFollower(userId), (_) => true);

  @override
  Future<Either<FollowerSharing, ApiError>> getSharing(String userId) =>
      apiCall(
        () => _service.getSharing(userId),
        (json) => FollowerSharing.fromJson(dataOf(json)),
      );

  @override
  Future<Either<bool, ApiError>> updateSharedCards(
    String userId, {
    required List<String> cardIds,
    String newCardPolicy = NewCardPolicy.ask,
  }) => apiCall(
    () => _service.putSharing(
      userId,
      cardIds: _intIds(cardIds),
      newCardPolicy: newCardPolicy,
    ),
    (_) => true,
  );

  @override
  Future<Either<List<CardAudienceMember>, ApiError>> getCardAudience(
    String cardId,
  ) => apiCall(() => _service.getCardAudience(cardId), _audience);

  @override
  Future<Either<List<CardAudienceMember>, ApiError>> setCardAudience(
    String cardId,
    List<String> userIds,
  ) => apiCall(() => _service.putCardAudience(cardId, userIds), _audience);

  static List<CardAudienceMember> _audience(Map<String, dynamic> json) =>
      listOf(dataOf(json), 'data').map(CardAudienceMember.fromJson).toList();

  @override
  Future<Either<bool, ApiError>> block(String userId) =>
      apiCall(() => _service.block(userId), (_) => true);

  @override
  Future<Either<bool, ApiError>> unblock(String userId) =>
      apiCall(() => _service.unblock(userId), (_) => true);

  @override
  Future<Either<FollowPage<BlockedUser>, ApiError>> getBlocks({
    String? cursor,
  }) => apiCall(
    () => _service.getBlocks(cursor: cursor),
    (json) => FollowPage.fromJson(dataOf(json), BlockedUser.fromJson),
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

  /// TODO: confirm the response with the backend. Read leniently:
  /// data: [card] | { "cards" | "data" | "items": [card] }, each card bare
  /// or wrapped as { "card": {...} } (like /me/cards).
  @override
  Future<Either<List<CreditCard>, ApiError>> getUserCards(String userId) =>
      apiCall(() => _service.getUserCards(userId), (json) {
        return [
          for (final c in _firstListOfMaps(json['data']) ?? const <Map>[])
            CreditCard.fromJson(_unwrapCard(c.cast<String, dynamic>())),
        ].where((c) => c.name.isNotEmpty).toList();
      });

  /// The card list wherever it sits: data itself, or data.cards / .data /
  /// .items / any other key holding a list of objects (one level deep).
  static List<Map>? _firstListOfMaps(Object? data) {
    if (data is List) return data.whereType<Map>().toList();
    if (data is! Map) return null;
    for (final key in ['cards', 'data', 'items', 'sharedCards', 'results']) {
      final found = _firstListOfMaps(data[key]);
      if (found != null) return found;
    }
    for (final v in data.values) {
      if (v is List && v.isNotEmpty && v.first is Map) {
        return v.whereType<Map>().toList();
      }
    }
    return null;
  }

  /// { "card": {...} } / { "creditCard": {...} } / { "product": {...} }
  /// -> the card itself, keeping "tags" / "applyUrl" from the wrapper.
  static Map<String, dynamic> _unwrapCard(Map<String, dynamic> item) {
    if (item['name'] != null) return item;
    for (final key in ['card', 'creditCard', 'product', 'cardProduct']) {
      final inner = item[key];
      if (inner is Map) {
        return {
          ...inner.cast<String, dynamic>(),
          if (item['tags'] != null) 'tags': item['tags'],
          if (item['applyUrl'] != null) 'applyUrl': item['applyUrl'],
        };
      }
    }
    return item;
  }
}

/// The API takes numeric card ids.
List<int> _intIds(List<String> ids) =>
    ids.map(int.tryParse).whereType<int>().toList();

final followRepoProvider = Provider<FollowRepo>((ref) {
  return ApiFollowRepo(ref.read(followServiceProvider));
});
