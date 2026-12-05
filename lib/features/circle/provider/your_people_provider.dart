import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/app_strings.dart' show AppStrings;
import '../../../core/error/api_error.dart';
import '../../../core/utils/either.dart';
import '../../../core/utils/message_utils.dart' show MessageUtils;
import '../domain/repo/follow_repo.dart';
import '../models/circle_person.dart';
import '../models/follow.dart';
import 'circle_provider.dart';

export '../models/follow.dart';

/// Following | Followers.
enum PeopleTab { following, followers }

/// One cursor-paged list.
class PagedList<T> {
  const PagedList({
    this.items = const [],
    this.nextCursor,
    this.total,
    this.isLoading = false,
    this.isLoaded = false,
  });

  final List<T> items;
  final String? nextCursor;
  final int? total; // from the server, when it sends one
  final bool isLoading; // first page or next page running
  final bool isLoaded; // first page finished (ok or failed)

  bool get hasMore => nextCursor != null;

  /// Count for the tab label.
  int get count => total ?? items.length;

  PagedList<T> copyWith({
    List<T>? items,
    int? total,
    bool? isLoading,
    bool? isLoaded,
  }) => PagedList(
    items: items ?? this.items,
    nextCursor: nextCursor,
    total: total ?? this.total,
    isLoading: isLoading ?? this.isLoading,
    isLoaded: isLoaded ?? this.isLoaded,
  );
}

class YourPeopleState {
  const YourPeopleState({
    this.tab = PeopleTab.followers,
    this.requests = const PagedList(),
    this.sent = const PagedList(),
    this.followers = const PagedList(),
    this.following = const PagedList(),
    this.declined = const {},
    this.busy = const {},
  });

  final PeopleTab tab;
  final PagedList<FollowRequest> requests; // incoming
  final PagedList<FollowRequest> sent; // outgoing, not approved yet
  final PagedList<Follower> followers;
  final PagedList<FollowedUser> following;

  /// Declined, but the API call waits a few seconds so "Undo" can cancel it.
  final Set<String> declined;
  final Set<String> busy; // user ids with a call running

  /// "2 waiting": requests not declined.
  int get waiting =>
      requests.items.where((r) => !declined.contains(r.user.id)).length;

  YourPeopleState copyWith({
    PeopleTab? tab,
    PagedList<FollowRequest>? requests,
    PagedList<FollowRequest>? sent,
    PagedList<Follower>? followers,
    PagedList<FollowedUser>? following,
    Set<String>? declined,
    Set<String>? busy,
  }) => YourPeopleState(
    tab: tab ?? this.tab,
    requests: requests ?? this.requests,
    sent: sent ?? this.sent,
    followers: followers ?? this.followers,
    following: following ?? this.following,
    declined: declined ?? this.declined,
    busy: busy ?? this.busy,
  );
}

/// "Your people": followers (+ follow requests) and the people the user
/// follows (+ requests the user sent).
class YourPeopleNotifier extends Notifier<YourPeopleState> {
  /// How long "Undo" shows after Decline before the request is declined.
  static const undoWindow = Duration(seconds: 6);

  late FollowRepo _repo;
  final _timers = <String, Timer>{};

  /// Something here changed Home's circle (follow, remove, block ...).
  /// Home is reloaded once, when the screen closes, not after every tap.
  bool _homeStale = false;
  MessageUtils get _messages => MessageUtils();

  @override
  YourPeopleState build() {
    _repo = ref.read(followRepoProvider);
    final repo = _repo;
    final circle = ref.read(circleProvider.notifier);
    ref.onDispose(() {
      if (_homeStale) circle.refreshSoon();
      // Leaving the screen inside the undo window still declines.
      for (final entry in _timers.entries) {
        entry.value.cancel();
        repo.decline(entry.key);
      }
      _timers.clear();
    });
    Future.microtask(loadAll);
    return const YourPeopleState();
  }

  void selectTab(PeopleTab tab) => state = state.copyWith(tab: tab);

  /// First page of every list (again). Old lists stay on screen meanwhile.
  Future<void> loadAll() async {
    await [
      _loadRequests(more: false),
      _loadSent(more: false),
      _loadFollowers(more: false),
      _loadFollowing(more: false),
    ].wait;
  }

  /// Next page of the list on screen.
  Future<void> loadMore() async {
    switch (state.tab) {
      case PeopleTab.followers:
        final l = state.followers;
        if (!l.isLoading && l.hasMore) await _loadFollowers(more: true);
      case PeopleTab.following:
        final l = state.following;
        if (!l.isLoading && l.hasMore) await _loadFollowing(more: true);
    }
  }

  Future<void> _loadRequests({required bool more}) => _page(
    get: () => state.requests,
    set: (l) => state = state.copyWith(requests: l),
    fetch: (c) => _repo.getRequests(FollowDirection.incoming, cursor: c),
    more: more,
  );

  Future<void> _loadSent({required bool more}) => _page(
    get: () => state.sent,
    set: (l) => state = state.copyWith(sent: l),
    fetch: (c) => _repo.getRequests(FollowDirection.outgoing, cursor: c),
    more: more,
  );

  Future<void> _loadFollowers({required bool more}) => _page(
    get: () => state.followers,
    set: (l) => state = state.copyWith(followers: l),
    fetch: (c) async {
      final result = await _repo.getFollowers(cursor: c);
      if (result.isRight) return result;
      final page = result.getLeft();
      return Either.left(
        FollowPage(
          items: await _withSharing(page.items),
          nextCursor: page.nextCursor,
          total: page.total,
        ),
      );
    },
    more: more,
  );

  /// GET /me/followers doesn't say which cards each follower sees, so
  /// GET /me/followers/{id}/sharing for each one (in parallel). A failed
  /// call keeps what the list had for them (or what the page sent).
  Future<List<Follower>> _withSharing(List<Follower> followers) async {
    final known = {
      for (final f in state.followers.items) f.user.id: f.sharedCardIds,
    };
    return [
      for (final f in followers)
        _repo
            .getSharing(f.user.id)
            .then(
              (r) => r.isLeft
                  ? f.withSharedCards(r.getLeft().cardIds)
                  : f.sharedCardIds.isEmpty && known[f.user.id] != null
                  ? f.withSharedCards(known[f.user.id]!)
                  : f,
            ),
    ].wait;
  }

  Future<void> _loadFollowing({required bool more}) => _page(
    get: () => state.following,
    set: (l) => state = state.copyWith(following: l),
    fetch: (c) => _repo.getFollowing(cursor: c),
    more: more,
  );

  Future<void> _page<T>({
    required PagedList<T> Function() get,
    required void Function(PagedList<T>) set,
    required Future<Either<FollowPage<T>, ApiError>> Function(String?) fetch,
    required bool more,
  }) async {
    final old = get();
    set(old.copyWith(isLoading: true));
    final result = await fetch(more ? old.nextCursor : null);
    if (!ref.mounted) return;
    result.fold(
      (page) => set(
        PagedList(
          items: more ? [...get().items, ...page.items] : page.items,
          nextCursor: page.nextCursor,
          total: page.total,
          isLoaded: true,
        ),
      ),
      (e) {
        set(get().copyWith(isLoading: false, isLoaded: true));
        _messages.showErrorMessage(e.message);
      },
    );
  }

  // ---------------- Follow requests ----------------

  /// Approve and share [cardIds]; they move to the followers list.
  Future<bool> approve(FollowRequest request, List<String> cardIds) async {
    final id = request.user.id;
    final ok = await _run(id, () => _repo.accept(id, cardIds: cardIds));
    if (!ok) return false;
    final followers = state.followers;
    state = state.copyWith(
      requests: _without(state.requests, id),
      followers: followers.copyWith(
        items: [
          Follower(
            user: request.user,
            followedAt: DateTime.now(),
            newCardPolicy: NewCardPolicy.ask,
            sharedCardIds: cardIds,
          ),
          ...followers.items.where((f) => f.user.id != id),
        ],
        total: followers.total == null ? null : followers.total! + 1,
      ),
    );
    return true;
  }

  /// Shows "Request declined · Undo"; declines after [undoWindow].
  void decline(String userId) {
    if (state.declined.contains(userId)) return;
    state = state.copyWith(declined: {...state.declined, userId});
    _timers[userId] = Timer(undoWindow, () => _commitDecline(userId));
  }

  void undoDecline(String userId) {
    _timers.remove(userId)?.cancel();
    state = state.copyWith(declined: {...state.declined}..remove(userId));
  }

  Future<void> _commitDecline(String userId) async {
    _timers.remove(userId);
    final result = await _repo.decline(userId);
    if (!ref.mounted) return;
    final declined = {...state.declined}..remove(userId);
    if (result.isRight) {
      state = state.copyWith(declined: declined); // back to Approve / ✕
      _messages.showErrorMessage(result.getRight().message);
      return;
    }
    state = state.copyWith(
      declined: declined,
      requests: _without(state.requests, userId),
    );
    _refreshHome();
  }

  /// Cancel a request the user sent.
  Future<void> cancelSent(String userId) async {
    final ok = await _run(userId, () => _repo.unfollow(userId));
    if (ok) state = state.copyWith(sent: _without(state.sent, userId));
  }

  // ---------------- Followers ----------------

  /// GET what [follower] sees now (for the sheet). Falls back to the list's
  /// value when the call fails. null while another call runs for them.
  Future<List<String>?> loadSharing(Follower follower) async {
    final id = follower.user.id;
    if (state.busy.contains(id)) return null;
    state = state.copyWith(busy: {...state.busy, id});
    final result = await _repo.getSharing(id);
    if (!ref.mounted) return null;
    state = state.copyWith(busy: {...state.busy}..remove(id));
    return result.fold(
      (sharing) {
        _updateFollower(id, (f) => f.withSharedCards(sharing.cardIds));
        return sharing.cardIds;
      },
      (e) {
        _messages.showErrorMessage(e.message);
        return null;
      },
    );
  }

  /// DELETE /me/followers/{id}: they stop following (and seeing cards).
  Future<bool> removeFollower(String userId) async {
    final ok = await _run(userId, () => _repo.removeFollower(userId));
    if (!ok) return false;
    state = state.copyWith(followers: _dropFollower(state.followers, userId));
    _messages.showSuccessMessage(AppStrings.followerRemoved);
    return true;
  }

  /// POST /users/{id}/block: gone from every list here.
  Future<bool> block(String userId) async {
    _timers.remove(userId)?.cancel();
    final ok = await _run(userId, () => _repo.block(userId));
    if (!ok) return false;
    final following = state.following;
    state = state.copyWith(
      followers: _dropFollower(state.followers, userId),
      following: following.copyWith(
        items: following.items.where((f) => f.user.id != userId).toList(),
        total:
            following.total == null ||
                following.items.length ==
                    following.items.where((f) => f.user.id != userId).length
            ? following.total
            : following.total! - 1,
      ),
      requests: _without(state.requests, userId),
      sent: _without(state.sent, userId),
      declined: {...state.declined}..remove(userId),
    );
    _messages.showSuccessMessage(AppStrings.userBlocked);
    return true;
  }

  static PagedList<Follower> _dropFollower(
    PagedList<Follower> list,
    String userId,
  ) {
    final items = list.items.where((f) => f.user.id != userId).toList();
    final removed = items.length != list.items.length;
    return list.copyWith(
      items: items,
      total: list.total == null || !removed ? list.total : list.total! - 1,
    );
  }

  /// Change which cards [follower] sees.
  Future<void> updateSharedCards(Follower follower, List<String> ids) async {
    final id = follower.user.id;
    // Which of the user's cards a follower sees doesn't change Home.
    final ok = await _run(
      id,
      () => _repo.updateSharedCards(id, cardIds: ids),
      homeChanged: false,
    );
    if (!ok) return;
    _updateFollower(id, (f) => f.withSharedCards(ids));
    _messages.showSuccessMessage(AppStrings.sharedCardsUpdated);
  }

  /// "Follow back": sends a follow request. The new status, null on error.
  Future<FollowStatus?> followBack(String id) async {
    if (state.busy.contains(id)) return null;
    state = state.copyWith(busy: {...state.busy, id});
    final result = await _repo.follow(id);
    if (!ref.mounted) return null;
    state = state.copyWith(busy: {...state.busy}..remove(id));
    return result.fold(
      (status) {
        _refreshHome();
        final next = status == FollowStatus.none
            ? FollowStatus.requested
            : status;
        _updateFollower(id, (f) => f.withUser(f.user.withStatus(next)));
        _loadSent(more: false);
        if (next == FollowStatus.following) _loadFollowing(more: false);
        return next;
      },
      (e) {
        _messages.showErrorMessage(e.message);
        return null;
      },
    );
  }

  /// The follower with [id], when loaded.
  Follower? followerById(String id) =>
      state.followers.items.where((f) => f.user.id == id).firstOrNull;

  void _updateFollower(String id, Follower Function(Follower) change) {
    state = state.copyWith(
      followers: state.followers.copyWith(
        items: [
          for (final f in state.followers.items)
            f.user.id == id ? change(f) : f,
        ],
      ),
    );
  }

  // ---------------- Following ----------------

  Future<void> unfollow(String userId) async {
    final ok = await _run(userId, () => _repo.unfollow(userId));
    if (!ok) return;
    final following = state.following;
    state = state.copyWith(
      following: following.copyWith(
        items: following.items.where((f) => f.user.id != userId).toList(),
        total: following.total == null ? null : following.total! - 1,
      ),
    );
  }

  // ---------------- Helpers ----------------

  /// Runs [call] with [userId] marked busy. true on success.
  Future<bool> _run(
    String userId,
    Future<Either<bool, ApiError>> Function() call, {
    bool homeChanged = true,
  }) async {
    if (state.busy.contains(userId)) return false;
    state = state.copyWith(busy: {...state.busy, userId});
    final result = await call();
    if (!ref.mounted) return false;
    state = state.copyWith(busy: {...state.busy}..remove(userId));
    if (result.isRight) {
      _messages.showErrorMessage(result.getRight().message);
      return false;
    }
    if (homeChanged) _refreshHome();
    return true;
  }

  /// Home's circle counts + journey changed: reloaded when the screen closes.
  void _refreshHome() => _homeStale = true;

  static PagedList<FollowRequest> _without(
    PagedList<FollowRequest> list,
    String userId,
  ) => list.copyWith(
    items: list.items.where((r) => r.user.id != userId).toList(),
    total: list.total == null ? null : list.total! - 1,
  );
}

/// autoDispose: fresh every time the screen opens.
final yourPeopleProvider =
    NotifierProvider.autoDispose<YourPeopleNotifier, YourPeopleState>(
      YourPeopleNotifier.new,
    );
