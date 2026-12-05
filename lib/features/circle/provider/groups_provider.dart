import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error/api_error.dart';
import '../../../core/utils/message_utils.dart' show MessageUtils;
import '../domain/repo/group_repo.dart';
import '../models/group.dart';

/// The user's groups ("Your circle" > Friends > Groups).
class GroupsState {
  const GroupsState({this.isLoaded = false, this.groups = const []});

  final bool isLoaded;
  final List<CircleGroup> groups;
}

class GroupsNotifier extends Notifier<GroupsState> {
  GroupRepo get _repo => ref.read(groupRepoProvider);

  @override
  GroupsState build() {
    Future.microtask(load);
    return const GroupsState();
  }

  /// GET /me/groups. Errors stay quiet: the section just hides.
  Future<void> load() async {
    final result = await _repo.getGroups();
    if (!ref.mounted) return;
    result.fold(
      (groups) => state = GroupsState(isLoaded: true, groups: groups),
      (_) => state = GroupsState(isLoaded: true, groups: state.groups),
    );
  }

  /// POST /me/groups. Returns null on success, else the error.
  /// Pass the same [idempotencyKey] when retrying the same "Done" tap.
  Future<ApiError?> create({
    required String name,
    required List<String> memberIds,
    required String idempotencyKey,
  }) async {
    final result = await _repo.createGroup(
      name: name,
      memberIds: memberIds,
      idempotencyKey: idempotencyKey,
    );
    if (!ref.mounted) return null;
    return result.fold((group) {
      state = GroupsState(isLoaded: true, groups: [group, ...state.groups]);
      load(); // server copy (member count, order)
      return null;
    }, (error) => error);
  }

  /// PATCH /me/groups/{id}. Returns null on success, else the error.
  Future<ApiError?> update(
    String id, {
    required String name,
    required List<String> memberIds,
  }) async {
    final result = await _repo.updateGroup(
      id,
      name: name,
      memberIds: memberIds,
    );
    if (!ref.mounted) return null;
    return result.fold((_) {
      state = GroupsState(
        isLoaded: true,
        groups: [
          for (final g in state.groups)
            g.id == id
                ? CircleGroup(
                    id: g.id,
                    name: name,
                    memberCount: memberIds.length,
                    createdAt: g.createdAt,
                  )
                : g,
        ],
      );
      load(); // server copy
      return null;
    }, (error) => error);
  }

  /// DELETE /me/groups/{id}. Returns null on success, else the error.
  Future<ApiError?> delete(String id) async {
    final result = await _repo.deleteGroup(id);
    if (!ref.mounted) return null;
    return result.fold((_) {
      state = GroupsState(
        isLoaded: true,
        groups: state.groups.where((g) => g.id != id).toList(),
      );
      return null;
    }, (error) => error);
  }

  /// GET /me/groups/{id}; null on error (message shown).
  Future<GroupDetail?> detail(String id) async {
    final result = await _repo.getGroup(id);
    return result.fold((d) => d, (error) {
      MessageUtils().showErrorMessage(error.message);
      return null;
    });
  }
}

/// autoDispose: fresh state after logout / next login.
final groupsProvider =
    NotifierProvider.autoDispose<GroupsNotifier, GroupsState>(
      GroupsNotifier.new,
    );
