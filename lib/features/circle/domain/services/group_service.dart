import 'dart:math';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_provider.dart';

/// SERVICE = only talks to the groups API and returns the JSON.
class GroupService {
  GroupService(this._dio);
  final Dio _dio;

  /// POST /me/groups body: { "name": "Family", "memberIds": [...] }
  /// Header Idempotency-Key: the same key for retries of one create, so a
  /// retry never makes a second group.
  /// Error NOT_FOLLOWING -> data.userIds = members the user doesn't follow.
  Future<Map<String, dynamic>> createGroup({
    required String name,
    required List<String> memberIds,
    required String idempotencyKey,
  }) async {
    final response = await _dio.post(
      ApiEndpoints.groups,
      data: {'name': name, 'memberIds': memberIds},
      options: Options(headers: {'Idempotency-Key': idempotencyKey}),
    );
    return response.data as Map<String, dynamic>;
  }

  /// GET /me/groups -> data: { "data": [CircleGroup] }
  Future<Map<String, dynamic>> getGroups() async {
    final response = await _dio.get(ApiEndpoints.groups);
    return response.data as Map<String, dynamic>;
  }

  /// GET /me/groups/{id} -> data: GroupDetail
  Future<Map<String, dynamic>> getGroup(String id) async {
    final response = await _dio.get(ApiEndpoints.group(id));
    return response.data as Map<String, dynamic>;
  }

  /// PATCH /me/groups/{id} body: { "name", "memberIds" } (the full new
  /// member list) -> data: GroupDetail (or the group).
  /// TODO: confirm with the backend; the route isn't on staging yet.
  Future<Map<String, dynamic>> updateGroup(
    String id, {
    required String name,
    required List<String> memberIds,
  }) async {
    final response = await _dio.patch(
      ApiEndpoints.group(id),
      data: {'name': name, 'memberIds': memberIds},
    );
    return _body(response);
  }

  /// DELETE /me/groups/{id}.
  Future<Map<String, dynamic>> deleteGroup(String id) async {
    final response = await _dio.delete(ApiEndpoints.group(id));
    return _body(response);
  }

  /// May answer with an empty body (204).
  static Map<String, dynamic> _body(Response<dynamic> response) =>
      response.data is Map<String, dynamic>
      ? response.data as Map<String, dynamic>
      : {'success': true};

  /// Random 128-bit hex key for [createGroup].
  static String newIdempotencyKey() {
    final random = Random.secure();
    return List.generate(
      16,
      (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
  }
}

final groupServiceProvider = Provider<GroupService>((ref) {
  return GroupService(ref.read(dioProvider));
});
