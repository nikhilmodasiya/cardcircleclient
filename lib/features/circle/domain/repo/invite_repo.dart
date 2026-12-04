import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/api_error.dart';
import '../../../../core/network/api_call.dart';
import '../../../../core/utils/either.dart';
import '../../models/invite.dart';
import '../services/invite_service.dart';

/// REPO for the user's invite (code, link, share message). Never throws.
abstract class InviteRepo {
  Future<Either<Invite, ApiError>> getInvite();
}

/// Caches the invite: it is the same for the whole session.
class ApiInviteRepo implements InviteRepo {
  ApiInviteRepo(this._service);
  final InviteService _service;
  Invite? _cached;

  @override
  Future<Either<Invite, ApiError>> getInvite() async {
    final cached = _cached;
    if (cached != null) return Either.left(cached);
    final result = await apiCall(
      _service.getInvite,
      (json) => Invite.fromJson(dataOf(json)),
    );
    if (result.isLeft && result.getLeft().link.isNotEmpty) {
      _cached = result.getLeft();
    }
    return result;
  }
}

/// autoDispose: the cached invite goes away after logout.
final inviteRepoProvider = Provider.autoDispose<InviteRepo>((ref) {
  return ApiInviteRepo(ref.read(inviteServiceProvider));
});
