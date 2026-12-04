import 'package:url_launcher/url_launcher.dart';

import '../../../app/app_strings.dart' show AppStrings;
import '../domain/repo/invite_repo.dart';

/// GET /me/invite, then opens WhatsApp with the server's message (it has the
/// code + link) — to [phone] when set, else WhatsApp asks who to send to.
/// Returns an error message to show, or null when WhatsApp opened.
Future<String?> sendInviteOnWhatsApp(InviteRepo repo, {String? phone}) async {
  final invite = await repo.getInvite();
  if (invite.isRight) return invite.getRight().message;
  final text = Uri.encodeComponent(invite.getLeft().message);
  final digits = phone?.replaceAll(RegExp(r'\D'), '') ?? '';
  final uri = Uri.parse('https://wa.me/$digits?text=$text');
  try {
    if (await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      return null;
    }
  } catch (_) {}
  return AppStrings.cannotOpenLink;
}
