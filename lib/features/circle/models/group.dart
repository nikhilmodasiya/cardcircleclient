import '../../../core/utils/json_utils.dart';
import 'circle_person.dart';

/// GET /me/groups item (and POST /me/groups response):
/// { "id", "name", "memberCount": 3, "createdAt": "2026-12-01T..." }
class CircleGroup {
  const CircleGroup({
    required this.id,
    required this.name,
    this.memberCount = 0,
    this.createdAt,
  });

  final String id;
  final String name;
  final int memberCount;
  final DateTime? createdAt;

  factory CircleGroup.fromJson(Map<String, dynamic> json) => CircleGroup(
    id: json['id']?.toString() ?? '',
    name: json['name']?.toString() ?? '',
    memberCount: json['memberCount'] != null
        ? JsonUtils.toInt(json['memberCount'])
        : ((json['members'] as List?)?.length ?? 0),
    createdAt: _date(json['createdAt']),
  );
}

/// One member of a group:
/// { "user": { id, username, name, photoUrl, followStatus, followedBy },
///   "addedAt": "...", "sharedCardCount": 2 }
class GroupMember {
  const GroupMember({
    required this.user,
    this.addedAt,
    this.sharedCardCount = 0,
  });

  final CirclePerson user;
  final DateTime? addedAt;
  final int sharedCardCount; // their cards the user can see

  factory GroupMember.fromJson(Map<String, dynamic> json) => GroupMember(
    user: CirclePerson.fromJson(
      (json['user'] as Map?)?.cast<String, dynamic>() ?? {},
    ),
    addedAt: _date(json['addedAt']),
    sharedCardCount: JsonUtils.toInt(json['sharedCardCount']),
  );
}

/// GET /me/groups/{id} -> data: { "id", "name", "createdAt", "members": [...] }
class GroupDetail {
  const GroupDetail({required this.group, this.members = const []});

  final CircleGroup group;
  final List<GroupMember> members;

  factory GroupDetail.fromJson(Map<String, dynamic> data) {
    final members = ((data['members'] as List?) ?? const [])
        .whereType<Map>()
        .map((m) => GroupMember.fromJson(m.cast<String, dynamic>()))
        .toList();
    return GroupDetail(group: CircleGroup.fromJson(data), members: members);
  }
}

DateTime? _date(Object? v) => v is String ? DateTime.tryParse(v) : null;
