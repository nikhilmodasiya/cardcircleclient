import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/api_error.dart';
import '../../../../core/network/api_call.dart';
import '../../../../core/utils/either.dart';
import '../../models/group.dart';
import '../services/group_service.dart';

/// REPO for groups of people the user follows. Never throws.
abstract class GroupRepo {
  /// [idempotencyKey]: make one with GroupService.newIdempotencyKey() per
  /// "Create" tap and pass the same key when retrying it.
  /// Error code ApiError.notFollowing -> error.userIds can't be added.
  Future<Either<CircleGroup, ApiError>> createGroup({
    required String name,
    required List<String> memberIds,
    required String idempotencyKey,
  });

  Future<Either<List<CircleGroup>, ApiError>> getGroups();

  Future<Either<GroupDetail, ApiError>> getGroup(String id);

  /// New name and the full member list.
  /// Error code ApiError.notFollowing -> error.userIds can't be added.
  Future<Either<bool, ApiError>> updateGroup(
    String id, {
    required String name,
    required List<String> memberIds,
  });

  Future<Either<bool, ApiError>> deleteGroup(String id);
}

class ApiGroupRepo implements GroupRepo {
  ApiGroupRepo(this._service);
  final GroupService _service;

  @override
  Future<Either<CircleGroup, ApiError>> createGroup({
    required String name,
    required List<String> memberIds,
    required String idempotencyKey,
  }) => apiCall(
    () => _service.createGroup(
      name: name,
      memberIds: memberIds,
      idempotencyKey: idempotencyKey,
    ),
    // TODO: confirm the create response with the backend (assumed: group).
    (json) => CircleGroup.fromJson(dataOf(json)),
  );

  @override
  Future<Either<List<CircleGroup>, ApiError>> getGroups() => apiCall(
    _service.getGroups,
    (json) => listOf(dataOf(json), 'data').map(CircleGroup.fromJson).toList(),
  );

  @override
  Future<Either<GroupDetail, ApiError>> getGroup(String id) => apiCall(
    () => _service.getGroup(id),
    (json) => GroupDetail.fromJson(dataOf(json)),
  );

  @override
  Future<Either<bool, ApiError>> updateGroup(
    String id, {
    required String name,
    required List<String> memberIds,
  }) => apiCall(
    () => _service.updateGroup(id, name: name, memberIds: memberIds),
    (_) => true,
  );

  @override
  Future<Either<bool, ApiError>> deleteGroup(String id) =>
      apiCall(() => _service.deleteGroup(id), (_) => true);
}

final groupRepoProvider = Provider<GroupRepo>((ref) {
  return ApiGroupRepo(ref.read(groupServiceProvider));
});
