import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_provider.dart';

/// SERVICE = only talks to the invite API and returns the JSON.
class InviteService {
  InviteService(this._dio);
  final Dio _dio;

  /// GET /me/invite -> data: { "code", "link", "message" }
  Future<Map<String, dynamic>> getInvite() async {
    final response = await _dio.get(ApiEndpoints.invite);
    return response.data as Map<String, dynamic>;
  }
}

final inviteServiceProvider = Provider<InviteService>((ref) {
  return InviteService(ref.read(dioProvider));
});
