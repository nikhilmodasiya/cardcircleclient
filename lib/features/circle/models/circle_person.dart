import 'package:flutter/material.dart' show Color;

import '../../../app/app_colors.dart' show AppColors;
import '../../../core/utils/json_utils.dart';
import '../../../core/utils/phone_utils.dart';
import '../../cards/models/credit_card.dart';

/// Avatar colour picked from the id, so a person keeps the same colour.
Color avatarColorFor(String id) =>
    AppColors.avatarPalette[id.hashCode.abs() % AppColors.avatarPalette.length];

String initialsOf(String name) {
  final parts = name.trim().split(RegExp(r'\s+'));
  final letters = parts.where((p) => p.isNotEmpty).take(2).map((p) => p[0]);
  return letters.isEmpty ? '?' : letters.join().toUpperCase();
}

/// Follow state between the user and an app user
/// (API `followStatus` / `followedBy`: "none" | "requested" | "accepted").
enum FollowStatus {
  none,
  requested, // request sent, waiting for approval
  following; // approved -> in the circle

  static FollowStatus fromKey(Object? key) {
    final k = '$key'.toLowerCase();
    if (k == 'accepted') return FollowStatus.following;
    return values.firstWhere((s) => s.name == k, orElse: () => none);
  }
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
    this.cardCount,
    this._color,
  });

  final String id;
  final String name;
  final String? username; // null -> not on CardCircle yet
  final String? phone; // "+91 98200 41172"
  final String? photoUrl;
  final FollowStatus followStatus;
  final int? cardCount; // their cards, when the API sends it
  final Color? _color;

  Color get color => _color ?? avatarColorFor(id);
  bool get isOnApp => username != null;
  String get initials => initialsOf(name);

  CirclePerson withStatus(FollowStatus status) => CirclePerson(
    id: id,
    name: name,
    username: username,
    phone: phone,
    photoUrl: photoUrl,
    followStatus: status,
    cardCount: cardCount,
    color: _color,
  );

  String get firstName => name.trim().isEmpty
      ? displayName
      : name.trim().split(RegExp(r'\s+')).first;

  /// Name, else "@username".
  String get displayName => name.isNotEmpty ? name : '@${username ?? ''}';

  /// "@rohang" for app users, the phone number for everyone else.
  String get subtitle => isOnApp ? '@$username' : (phone ?? '');

  factory CirclePerson.fromJson(Map<String, dynamic> json) => CirclePerson(
    id: json['id']?.toString() ?? json['phone']?.toString() ?? '',
    name: json['name']?.toString() ?? '',
    username: JsonUtils.toStr(json['username']),
    phone: JsonUtils.toStr(json['phone']),
    photoUrl: JsonUtils.toStr(json['photoUrl']),
    followStatus: FollowStatus.fromKey(json['followStatus']),
    cardCount: json['cardCount'] == null
        ? null
        : JsonUtils.toInt(json['cardCount']),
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
/// API: { "id": "u9", "name": "Rahul Kumar", "username": "rahulk",
///        "photoUrl": null, "cards": [CreditCard] }
/// Each card may carry "tags" and "applyUrl" (friend profile).
class CircleFriend {
  const CircleFriend({
    required this.id,
    required this.name,
    required this.cards,
    this.username,
    this.photoUrl,
    this.youFollow = true,
    this.followsYou = false,
    this.cardCount,
    this._color,
  });

  final String id;
  final String name;
  final String? username;
  final String? photoUrl;
  final List<CreditCard> cards; // cards they share with the circle
  final bool youFollow; // the user follows them (can add them to a group)
  final bool followsYou; // they follow the user
  final int? cardCount; // from the API when [cards] isn't sent

  /// Cards to show as "N cards".
  int get shownCardCount => cards.isNotEmpty ? cards.length : (cardCount ?? 0);
  final Color? _color;

  Color get color => _color ?? avatarColorFor(id);
  String get initials => initialsOf(name);
  String get firstName => name.trim().split(RegExp(r'\s+')).first;

  factory CircleFriend.fromJson(Map<String, dynamic> json) => CircleFriend(
    id: json['id']?.toString() ?? '',
    name: json['name']?.toString() ?? '',
    username: JsonUtils.toStr(json['username']),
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

  CircleSummary withRequests({required int pending, required int incoming}) =>
      CircleSummary(
        isSetUp: isSetUp,
        friends: friends,
        cardCount: cardCount,
        pendingRequests: pending,
        incomingRequests: incoming,
      );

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

/// One item of GET /me/contacts/matches (and of the sync response's
/// `matches`): a number the user synced that belongs to a CardCircle user.
///
/// { "phone": "+919876543210",
///   "user": { "id", "username", "name", "photoUrl", "followStatus" } }
class ContactMatch {
  const ContactMatch({this.phone, required this.user});

  final String? phone; // E.164; null when the server can't say which number
  final Map<String, dynamic> user;

  factory ContactMatch.fromJson(Map<String, dynamic> json) => ContactMatch(
    phone: JsonUtils.toStr(json['phone']),
    user: (json['user'] as Map?)?.cast<String, dynamic>() ?? const {},
  );

  /// Shown under the name saved in the phonebook, else their CardCircle
  /// name, else their username (contact deleted since the last sync).
  CirclePerson toPerson(Map<String, String> nameByPhone) {
    final person = CirclePerson.fromJson(user);
    final saved = phone == null ? null : nameByPhone[phone];
    final name = [
      saved,
      person.name,
      person.username,
    ].firstWhere((n) => n != null && n.trim().isNotEmpty, orElse: () => '');
    return CirclePerson(
      id: person.id,
      name: name!,
      username: person.username,
      phone: phone == null ? null : PhoneUtils.format(phone!),
      photoUrl: person.photoUrl,
      followStatus: person.followStatus,
    );
  }
}

/// "Build your circle" lists, made on the device from the phonebook and the
/// server's matches (the server never gets contact names).
class ContactMatches {
  const ContactMatches({this.onApp = const [], this.notOnApp = const []});

  final List<CirclePerson> onApp; // "From your contacts"
  final List<CirclePerson> notOnApp; // "Not on CardCircle yet"

  factory ContactMatches.label(
    List<PhoneContact> contacts,
    List<ContactMatch> matches,
  ) {
    final nameByPhone = {
      for (final c in contacts)
        if (c.name.isNotEmpty) c.phone: c.name,
    };
    final matched = {for (final m in matches) m.phone};
    final onApp = [for (final m in matches) m.toPerson(nameByPhone)]
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    return ContactMatches(
      onApp: onApp,
      notOnApp: [
        for (final c in contacts)
          if (!matched.contains(c.phone))
            CirclePerson(
              id: c.phone,
              name: c.label,
              phone: PhoneUtils.format(c.phone),
            ),
      ],
    );
  }
}

/// A contact read from the phone. Stays on the device: only [phone] is ever
/// sent to the server.
class PhoneContact {
  const PhoneContact({required this.name, required this.phone});

  final String name; // phonebook display name, '' when the contact has none
  final String phone; // E.164

  String get label => name.isEmpty ? PhoneUtils.format(phone) : name;
}
