import 'package:flutter/material.dart' show Color;

import '../../../core/utils/json_utils.dart';
import '../../cards/models/credit_card.dart';

/// Avatar colours, picked from the id so a person keeps the same colour.
const _avatarColors = [
  Color(0xFFF2508B), // pink
  Color(0xFF2CC8E0), // cyan
  Color(0xFFF7A07A), // salmon
  Color(0xFFFBBF24), // amber
  Color(0xFFB8E831), // lime
  Color(0xFF93C5FD), // light blue
];

Color avatarColorFor(String id) =>
    _avatarColors[id.hashCode.abs() % _avatarColors.length];

String initialsOf(String name) {
  final parts = name.trim().split(RegExp(r'\s+'));
  final letters = parts.where((p) => p.isNotEmpty).take(2).map((p) => p[0]);
  return letters.isEmpty ? '?' : letters.join().toUpperCase();
}

/// Follow state between the user and an app user.
enum FollowStatus {
  none,
  requested, // request sent, waiting for approval
  following; // approved -> in the circle

  static FollowStatus fromKey(Object? key) => values.firstWhere(
    (s) => s.name == '$key'.toLowerCase(),
    orElse: () => FollowStatus.none,
  );
}

/// Someone from contacts / search on the "Build your circle" screen.
///
/// API: { "id": "u1", "name": "Aditya Bose", "username": "adib",
///        "phone": "+91 98200 41172", "photoUrl": null,
///        "followStatus": "requested" }
/// username == null -> not on CardCircle yet (invite instead of follow).
class CirclePerson {
  const CirclePerson({
    required this.id,
    required this.name,
    this.username,
    this.phone,
    this.photoUrl,
    this.followStatus = FollowStatus.none,
    this._color,
  });

  final String id;
  final String name;
  final String? username; // null -> not on CardCircle yet
  final String? phone; // "+91 98200 41172"
  final String? photoUrl;
  final FollowStatus followStatus;
  final Color? _color;

  Color get color => _color ?? avatarColorFor(id);
  bool get isOnApp => username != null;
  String get initials => initialsOf(name);

  /// "@rohang" for app users, the phone number for everyone else.
  String get subtitle => isOnApp ? '@$username' : (phone ?? '');

  factory CirclePerson.fromJson(Map<String, dynamic> json) => CirclePerson(
    id: json['id']?.toString() ?? json['phone']?.toString() ?? '',
    name: json['name']?.toString() ?? '',
    username: JsonUtils.toStr(json['username']),
    phone: JsonUtils.toStr(json['phone']),
    photoUrl: JsonUtils.toStr(json['photoUrl']),
    followStatus: FollowStatus.fromKey(json['followStatus']),
  );

  /// Local search (contacts list + mock).
  bool matches(String query) {
    final q = query.trim().toLowerCase().replaceFirst('@', '');
    if (q.isEmpty) return false;
    final digits = q.replaceAll(RegExp(r'\D'), '');
    return name.toLowerCase().contains(q) ||
        (username?.contains(q) ?? false) ||
        (digits.length >= 3 &&
            (phone?.replaceAll(RegExp(r'\D'), '').contains(digits) ?? false));
  }
}

/// A friend already in the circle (Home "Your circle" card).
///
/// API: { "id": "u9", "name": "Rahul Kumar", "photoUrl": null,
///        "cards": [CreditCard] }
class CircleFriend {
  const CircleFriend({
    required this.id,
    required this.name,
    required this.cards,
    this.photoUrl,
    this._color,
  });

  final String id;
  final String name;
  final String? photoUrl;
  final List<CreditCard> cards; // cards they share with the circle
  final Color? _color;

  Color get color => _color ?? avatarColorFor(id);
  String get initials => initialsOf(name);

  factory CircleFriend.fromJson(Map<String, dynamic> json) => CircleFriend(
    id: json['id']?.toString() ?? '',
    name: json['name']?.toString() ?? '',
    photoUrl: JsonUtils.toStr(json['photoUrl']),
    cards: ((json['cards'] as List?) ?? const [])
        .whereType<Map>()
        .map((c) => CreditCard.fromJson(c.cast<String, dynamic>()))
        .toList(),
  );
}

/// GET /circle/summary -> data:
/// { "isSetUp": true, "friends": [CircleFriend], "cardCount": 8,
///   "pendingRequests": 5, "incomingRequests": 2 }
class CircleSummary {
  const CircleSummary({
    this.isSetUp = false,
    this.friends = const [],
    this.cardCount,
    this.pendingRequests = 0,
    this.incomingRequests = 0,
  });

  final bool isSetUp; // step 2 done ("Swipe to enter CardCircle")
  final List<CircleFriend> friends; // approved
  final int? cardCount; // from the server; else counted from friends
  final int pendingRequests; // sent by the user, not approved yet
  final int incomingRequests; // "2 people want to follow you"

  factory CircleSummary.fromJson(Map<String, dynamic> data) => CircleSummary(
    isSetUp: data['isSetUp'] == true,
    friends: ((data['friends'] as List?) ?? const [])
        .whereType<Map>()
        .map((f) => CircleFriend.fromJson(f.cast<String, dynamic>()))
        .toList(),
    cardCount: data['cardCount'] == null
        ? null
        : JsonUtils.toInt(data['cardCount']),
    pendingRequests: JsonUtils.toInt(data['pendingRequests']),
    incomingRequests: JsonUtils.toInt(data['incomingRequests']),
  );
}

/// POST /contacts/match -> data: { "onApp": [CirclePerson],
///                                 "notOnApp": [CirclePerson] }
class ContactMatches {
  const ContactMatches({this.onApp = const [], this.notOnApp = const []});

  final List<CirclePerson> onApp; // "From your contacts"
  final List<CirclePerson> notOnApp; // "Not on CardCircle yet"

  factory ContactMatches.fromJson(Map<String, dynamic> data) {
    List<CirclePerson> people(String key) => ((data[key] as List?) ?? const [])
        .whereType<Map>()
        .map((p) => CirclePerson.fromJson(p.cast<String, dynamic>()))
        .toList();
    return ContactMatches(onApp: people('onApp'), notOnApp: people('notOnApp'));
  }
}

/// A contact read from the phone.
class PhoneContact {
  const PhoneContact({required this.name, required this.phone});

  final String name;
  final String phone;

  Map<String, dynamic> toJson() => {'name': name, 'phone': phone};
}
