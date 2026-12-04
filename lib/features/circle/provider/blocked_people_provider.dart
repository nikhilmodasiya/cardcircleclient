import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/app_strings.dart' show AppStrings;
import '../../../core/utils/message_utils.dart' show MessageUtils;
import '../domain/repo/follow_repo.dart';
import '../models/follow.dart';
import 'your_people_provider.dart' show PagedList;

export '../models/follow.dart' show BlockedUser;

class BlockedPeopleState {
  const BlockedPeopleState({
    this.list = const PagedList(),
    this.busy = const {},
  });

  final PagedList<BlockedUser> list;
  final Set<String> busy; // unblock running

  BlockedPeopleState copyWith({
    PagedList<BlockedUser>? list,
    Set<String>? busy,
  }) => BlockedPeopleState(list: list ?? this.list, busy: busy ?? this.busy);
}

/// GET /me/blocks + unblock (DELETE /users/{id}/block).
class BlockedPeopleNotifier extends Notifier<BlockedPeopleState> {
  FollowRepo get _repo => ref.read(followRepoProvider);
  MessageUtils get _messages => MessageUtils();

  @override
  BlockedPeopleState build() {
    Future.microtask(load);
    return const BlockedPeopleState();
  }

  Future<void> load() => _fetch(more: false);

  Future<void> loadMore() async {
    final l = state.list;
    if (!l.isLoading && l.hasMore) await _fetch(more: true);
  }

  Future<void> _fetch({required bool more}) async {
    final old = state.list;
    state = state.copyWith(list: old.copyWith(isLoading: true));
    final result = await _repo.getBlocks(cursor: more ? old.nextCursor : null);
    if (!ref.mounted) return;
    result.fold(
      (page) => state = state.copyWith(
        list: PagedList(
          items: more ? [...state.list.items, ...page.items] : page.items,
          nextCursor: page.nextCursor,
          total: page.total,
          isLoaded: true,
        ),
      ),
      (e) {
        state = state.copyWith(
          list: state.list.copyWith(isLoading: false, isLoaded: true),
        );
        _messages.showErrorMessage(e.message);
      },
    );
  }

  Future<void> unblock(String userId) async {
    if (state.busy.contains(userId)) return;
    state = state.copyWith(busy: {...state.busy, userId});
    final result = await _repo.unblock(userId);
    if (!ref.mounted) return;
    state = state.copyWith(busy: {...state.busy}..remove(userId));
    if (result.isRight) {
      _messages.showErrorMessage(result.getRight().message);
      return;
    }
    state = state.copyWith(
      list: state.list.copyWith(
        items: state.list.items.where((b) => b.user.id != userId).toList(),
      ),
    );
    _messages.showSuccessMessage(AppStrings.userUnblocked);
  }
}

/// autoDispose: fresh every time the screen opens.
final blockedPeopleProvider =
    NotifierProvider.autoDispose<BlockedPeopleNotifier, BlockedPeopleState>(
      BlockedPeopleNotifier.new,
    );
