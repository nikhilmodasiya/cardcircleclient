import '../../../core/utils/json_utils.dart';
import '../../cards/models/credit_card.dart';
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
/// { "user", "followedAt", "sharedCardCount": 2 } (cards themselves are not
/// sent; reads "cardCount" / "cards" too in case they are).
class FollowedUser {
  const FollowedUser({
    required this.user,
    this.cardCount = 0,
    this.followedAt,
    this.cards = const [],
  });

  final CirclePerson user;
  final int cardCount;
  final DateTime? followedAt;
  final List<CreditCard> cards; // their cards, when the API sends them

  factory FollowedUser.fromJson(Map<String, dynamic> json) => FollowedUser(
    user: CirclePerson.fromJson(_map(json['user'])),
    cardCount: json['sharedCardCount'] != null
        ? JsonUtils.toInt(json['sharedCardCount'])
        : json['cardCount'] != null
        ? JsonUtils.toInt(json['cardCount'])
        : ((json['cards'] as List?)?.length ?? 0),
    followedAt: _date(json['followedAt']),
    cards: [
      for (final c in ((json['cards'] as List?) ?? const []).whereType<Map>())
        if (c['name'] != null) CreditCard.fromJson(c.cast<String, dynamic>()),
    ],
  );
}

/// GET /me/followers/{userId}/sharing: which of the user's cards one
/// follower sees.
/// TODO: confirm the response with the backend. Read leniently:
/// data: { "cards": [{ "cardId": 158, "shared": true }], "newCardPolicy" }
/// (or "data" instead of "cards", or "cardIds": [158]).
class FollowerSharing {
  const FollowerSharing({this.cardIds = const [], this.newCardPolicy});

  final List<String> cardIds; // shared wallet card ids
  final String? newCardPolicy;

  factory FollowerSharing.fromJson(Map<String, dynamic> data) {
    final ids = data['cardIds'] ?? data['sharedCardIds'];
    final items = (data['cards'] ?? data['data']) as List?;
    return FollowerSharing(
      cardIds: ids is List
          ? [for (final id in ids) '$id']
          : [
              for (final c in (items ?? const []).whereType<Map>())
                if (c['shared'] != false && _cardIdOf(c) != null) _cardIdOf(c)!,
            ],
      newCardPolicy: JsonUtils.toStr(data['newCardPolicy']),
    );
  }

  static String? _cardIdOf(Map c) {
    final id = c['cardId'] ?? (c['card'] is Map ? c['card']['id'] : c['id']);
    return id?.toString();
  }
}

/// GET / PUT /me/cards/{cardId}/audience item: a follower and whether they
/// see this card.
/// { "user": { id, username, name, photoUrl }, "shared": true,
///   "newCardPolicy": "ask" }
class CardAudienceMember {
  const CardAudienceMember({
    required this.user,
    this.shared = false,
    this.newCardPolicy,
  });

  final CirclePerson user;
  final bool shared;
  final String? newCardPolicy;

  factory CardAudienceMember.fromJson(Map<String, dynamic> json) =>
      CardAudienceMember(
        user: CirclePerson.fromJson(_map(json['user'])),
        shared: json['shared'] == true,
        newCardPolicy: JsonUtils.toStr(json['newCardPolicy']),
      );
}

/// GET /me/blocks item.
/// TODO: confirm the shape with the backend; reads { "user": {...},
/// "blockedAt" } or a bare user object.
class BlockedUser {
  const BlockedUser({required this.user, this.blockedAt});

  final CirclePerson user;
  final DateTime? blockedAt;

  factory BlockedUser.fromJson(Map<String, dynamic> json) => BlockedUser(
    user: CirclePerson.fromJson(
      json['user'] is Map ? _map(json['user']) : json,
    ),
    blockedAt: _date(json['blockedAt'] ?? json['createdAt']),
  );
}

Map<String, dynamic> _map(Object? v) =>
    (v as Map?)?.cast<String, dynamic>() ?? {};

DateTime? _date(Object? v) => v is String ? DateTime.tryParse(v) : null;
