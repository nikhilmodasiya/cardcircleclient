import '../../../core/utils/json_utils.dart';
import 'circle_person.dart';

/// One page of a cursor list:
/// data: { "data": [...], "nextCursor": null, "total": 248 }.
/// TODO: confirm "total" with the backend; without it the screens count the
/// loaded items.
class FollowPage<T> {
  const FollowPage({this.items = const [], this.nextCursor, this.total});

  final List<T> items;
  final String? nextCursor; // null -> last page
  final int? total; // whole list, all pages

  bool get hasMore => nextCursor != null;

  factory FollowPage.fromJson(
    Map<String, dynamic> data,
    T Function(Map<String, dynamic>) item,
  ) => FollowPage(
    items: ((data['data'] as List?) ?? const [])
        .whereType<Map>()
        .map((e) => item(e.cast<String, dynamic>()))
        .toList(),
    nextCursor: JsonUtils.toStr(data['nextCursor']),
    total: data['total'] == null ? null : JsonUtils.toInt(data['total']),
  );
}

/// Which follow requests: sent to me, or sent by me.
enum FollowDirection { incoming, outgoing }

/// What a follower sees of cards the user adds later.
/// TODO: confirm the other values with the backend ("ask" is the only one
/// seen so far).
class NewCardPolicy {
  static const String ask = 'ask';
}

/// GET /me/follow-requests item:
/// { "user": { id, username, name, photoUrl, followStatus, followedBy },
///   "requestedAt": "2026-12-01T19:05:52.201Z" }
class FollowRequest {
  const FollowRequest({required this.user, this.requestedAt});

  final CirclePerson user;
  final DateTime? requestedAt;

  factory FollowRequest.fromJson(Map<String, dynamic> json) => FollowRequest(
    user: CirclePerson.fromJson(_map(json['user'])),
    requestedAt: _date(json['requestedAt']),
  );
}

/// GET /me/followers item:
/// { "user": {...}, "followedAt": "...", "newCardPolicy": "ask",
///   "cards": [{ "cardId": 158, "shared": true }] }
/// TODO: confirm "cards" with the backend (same shape as the accept
/// response); "sharedCardIds": [158] is read too.
class Follower {
  const Follower({
    required this.user,
    this.followedAt,
    this.newCardPolicy,
    this.sharedCardIds = const [],
  });

  final CirclePerson user;
  final DateTime? followedAt;
  final String? newCardPolicy;
  final List<String> sharedCardIds; // the user's cards this follower sees

  Follower withSharedCards(List<String> ids) => Follower(
    user: user,
    followedAt: followedAt,
    newCardPolicy: newCardPolicy,
    sharedCardIds: ids,
  );

  Follower withUser(CirclePerson user) => Follower(
    user: user,
    followedAt: followedAt,
    newCardPolicy: newCardPolicy,
    sharedCardIds: sharedCardIds,
  );

  factory Follower.fromJson(Map<String, dynamic> json) => Follower(
    user: CirclePerson.fromJson(_map(json['user'])),
    followedAt: _date(json['followedAt']),
    newCardPolicy: JsonUtils.toStr(json['newCardPolicy']),
    sharedCardIds: _sharedIds(json),
  );
}

List<String> _sharedIds(Map<String, dynamic> json) {
  final ids = json['sharedCardIds'];
  if (ids is List) return [for (final id in ids) '$id'];
  return [
    for (final c in ((json['cards'] as List?) ?? const []).whereType<Map>())
      if (c['shared'] != false && c['cardId'] != null) '${c['cardId']}',
  ];
}

/// GET /me/following item: someone the user follows and how many of their
/// cards the user can see.
/// TODO: confirm the card count field with the backend (list was empty in
/// testing); reads "cardCount", else the length of "cards".
class FollowedUser {
  const FollowedUser({required this.user, this.cardCount = 0, this.followedAt});

  final CirclePerson user;
  final int cardCount;
  final DateTime? followedAt;

  factory FollowedUser.fromJson(Map<String, dynamic> json) => FollowedUser(
    user: CirclePerson.fromJson(_map(json['user'])),
    cardCount: json['cardCount'] != null
        ? JsonUtils.toInt(json['cardCount'])
        : ((json['cards'] as List?)?.length ?? 0),
    followedAt: _date(json['followedAt']),
  );
}

Map<String, dynamic> _map(Object? v) =>
    (v as Map?)?.cast<String, dynamic>() ?? {};

DateTime? _date(Object? v) => v is String ? DateTime.tryParse(v) : null;
