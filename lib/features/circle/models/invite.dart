import '../../../core/utils/json_utils.dart';

/// GET /me/invite -> data:
/// { "code": "YCMZQB4Q", "link": "https://cardcircle.app/i/YCMZQB4Q",
///   "message": "I use CardCircle ... https://cardcircle.app/i/YCMZQB4Q" }
class Invite {
  const Invite({required this.code, required this.link, required this.message});

  final String code;
  final String link;
  final String message; // ready to share; already has the code and link

  factory Invite.fromJson(Map<String, dynamic> data) {
    final link = JsonUtils.toStr(data['link']) ?? '';
    return Invite(
      code: JsonUtils.toStr(data['code']) ?? '',
      link: link,
      message: JsonUtils.toStr(data['message']) ?? link,
    );
  }
}
