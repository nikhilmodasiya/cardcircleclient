import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_provider.dart';

/// SERVICE = only talks to the follow API and returns the JSON.
class FollowService {
  FollowService(this._dio);
  final Dio _dio;

  /// POST /users/{id}/follow -> data: { "followStatus": "requested" }
  Future<Map<String, dynamic>> follow(String userId) async {
    final response = await _dio.post(ApiEndpoints.follow(userId));
    return response.data as Map<String, dynamic>;
  }

  /// DELETE /users/{id}/follow: unfollow, or cancel my request.
  Future<Map<String, dynamic>> unfollow(String userId) async {
    final response = await _dio.delete(ApiEndpoints.follow(userId));
    return _body(response);
  }

  /// GET /me/follow-requests?direction=incoming|outgoing&limit=&cursor=
  /// -> data: { "data": [FollowRequest], "nextCursor": null }
  Future<Map<String, dynamic>> getRequests({
    required String direction,
    int limit = 20,
    String? cursor,
  }) async {
    final response = await _dio.get(
      ApiEndpoints.followRequests,
      queryParameters: {
        'direction': direction,
        'limit': limit,
        'cursor': ?cursor,
      },
    );
    return response.data as Map<String, dynamic>;
  }

  /// POST /me/follow-requests/{userId}/accept
  /// body: { "cardIds": [158], "newCardPolicy": "ask" }
  /// -> data: { "newCardPolicy", "cards": [{ "cardId", "shared" }] }
  Future<Map<String, dynamic>> accept(
    String userId, {
    required List<int> cardIds,
    required String newCardPolicy,
  }) async {
    final response = await _dio.post(
      ApiEndpoints.acceptFollowRequest(userId),
      data: {'cardIds': cardIds, 'newCardPolicy': newCardPolicy},
    );
    return response.data as Map<String, dynamic>;
  }

  /// POST /me/follow-requests/{userId}/decline
  Future<Map<String, dynamic>> decline(String userId) async {
    final response = await _dio.post(ApiEndpoints.declineFollowRequest(userId));
    return _body(response);
  }

  /// DELETE /me/followers/{userId}: remove a follower.
  Future<Map<String, dynamic>> removeFollower(String userId) async {
    final response = await _dio.delete(ApiEndpoints.follower(userId));
    return _body(response);
  }

  /// GET /me/followers/{userId}/sharing: which cards one follower sees.
  Future<Map<String, dynamic>> getSharing(String userId) async {
    final response = await _dio.get(ApiEndpoints.followerSharing(userId));
    return response.data as Map<String, dynamic>;
  }

  /// PUT /me/followers/{userId}/sharing
  /// body: { "cardIds": [158], "newCardPolicy": "ask" }
  /// TODO: confirm the body with the backend (same as accept for now).
  Future<Map<String, dynamic>> putSharing(
    String userId, {
    required List<int> cardIds,
    required String newCardPolicy,
  }) async {
    final response = await _dio.put(
      ApiEndpoints.followerSharing(userId),
      data: {'cardIds': cardIds, 'newCardPolicy': newCardPolicy},
    );
    return _body(response);
  }

  /// GET /me/cards/{cardId}/audience
  /// -> data: { "data": [{ user, shared, newCardPolicy }] }
  Future<Map<String, dynamic>> getCardAudience(String cardId) async {
    final response = await _dio.get(ApiEndpoints.cardAudience(cardId));
    return response.data as Map<String, dynamic>;
  }

  /// PUT /me/cards/{cardId}/audience body: { "userIds": [...] }: exactly
  /// these followers see the card. -> same shape as GET.
  Future<Map<String, dynamic>> putCardAudience(
    String cardId,
    List<String> userIds,
  ) async {
    final response = await _dio.put(
      ApiEndpoints.cardAudience(cardId),
      data: {'userIds': userIds},
    );
    return response.data as Map<String, dynamic>;
  }

  /// POST /users/{id}/block
  Future<Map<String, dynamic>> block(String userId) async {
    final response = await _dio.post(ApiEndpoints.block(userId));
    return _body(response);
  }

  /// DELETE /users/{id}/block
  Future<Map<String, dynamic>> unblock(String userId) async {
    final response = await _dio.delete(ApiEndpoints.block(userId));
    return _body(response);
  }

  /// GET /me/blocks -> data: { "data": [BlockedUser], "nextCursor" }
  Future<Map<String, dynamic>> getBlocks({int limit = 20, String? cursor}) =>
      _page(ApiEndpoints.blocks, limit, cursor);

  /// GET /me/followers -> data: { "data": [Follower], "nextCursor" }
  Future<Map<String, dynamic>> getFollowers({int limit = 20, String? cursor}) =>
      _page(ApiEndpoints.followers, limit, cursor);

  /// GET /users/{id}/cards: the cards [userId] shares with the user.
  Future<Map<String, dynamic>> getUserCards(String userId) async {
    final response = await _dio.get(ApiEndpoints.userCards(userId));
    return response.data as Map<String, dynamic>;
  }

  /// GET /me/following -> data: { "data": [FollowedUser], "nextCursor" }
  Future<Map<String, dynamic>> getFollowing({int limit = 20, String? cursor}) =>
      _page(ApiEndpoints.following, limit, cursor);

  Future<Map<String, dynamic>> _page(
    String path,
    int limit,
    String? cursor,
  ) async {
    final response = await _dio.get(
      path,
      queryParameters: {'limit': limit, 'cursor': ?cursor},
    );
    return response.data as Map<String, dynamic>;
  }

  /// DELETE / decline may answer with an empty body (204).
  static Map<String, dynamic> _body(Response<dynamic> response) =>
      response.data is Map<String, dynamic>
      ? response.data as Map<String, dynamic>
      : {'success': true};
}

final followServiceProvider = Provider<FollowService>((ref) {
  return FollowService(ref.read(dioProvider));
});
