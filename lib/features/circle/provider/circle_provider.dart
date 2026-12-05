import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/message_utils.dart' show MessageUtils;
import '../../../app/app_constants.dart' show AppConstants;
import '../../home/provider/journey_provider.dart';
import '../../cards/models/credit_card.dart';
import '../domain/repo/circle_repo.dart';
import '../domain/repo/follow_repo.dart';
import '../models/follow.dart';
import '../models/circle_person.dart';

/// The user's circle (Home "Your circle" card + step 2 done).
class CircleState {
  const CircleState({
    this.isLoading = false,
    this.isLoaded = false,
    this.summary = const CircleSummary(),
  });

  final bool isLoading;
  final bool isLoaded; // first load finished (ok or failed)
  final CircleSummary summary;

  bool get isSetUp => summary.isSetUp;
  List<CircleFriend> get friends => summary.friends;
  int get pendingRequests => summary.pendingRequests;
  int get incomingRequests => summary.incomingRequests;
  int get cardCount =>
      summary.cardCount ?? friends.fold(0, (sum, f) => sum + f.cards.length);
}

class CircleNotifier extends Notifier<CircleState> {
  CircleRepo get _repo => ref.read(circleRepoProvider);
  Timer? _refreshDebounce;
  Future<void>? _loading; // the load running now, if any

  @override
  CircleState build() {
    ref.onDispose(() => _refreshDebounce?.cancel());
    Future.microtask(load);
    return const CircleState(isLoading: true);
  }

  /// Keeps the last circle on screen while fetching and swaps it in one go
  /// (no 0 -> N flicker on Home when coming back to it).
  /// Calls made while a load runs join it instead of starting another
  /// (Home and a closing screen both ask for one on the way back).
  Future<void> load() {
    _refreshDebounce?.cancel(); // this load covers a pending refreshSoon
    return _loading ??= _load().whenComplete(() => _loading = null);
  }

  Future<void> _load() async {
    state = CircleState(
      isLoading: true,
      isLoaded: state.isLoaded,
      summary: state.summary,
    );
    final result = await _repo.getSummary();
    if (!ref.mounted) return;
    if (result.isRight) {
      state = CircleState(isLoaded: true, summary: state.summary);
      MessageUtils().showErrorMessage(result.getRight().message);
      return;
    }
    var summary = result.getLeft();
    if (AppConstants.mockCircleApi) {
      final (counts, friends) = await (_requestCounts(), _realFriends()).wait;
      if (!ref.mounted) return;
      final old = state.summary; // keep the last value of a failed call
      summary = CircleSummary(
        isSetUp: summary.isSetUp,
        friends: friends ?? old.friends,
        pendingRequests: counts?.$1 ?? old.pendingRequests,
        incomingRequests: counts?.$2 ?? old.incomingRequests,
      );
    }
    state = CircleState(isLoaded: true, summary: summary);
  }

  /// The summary is mocked: "requests pending" / "want to follow you" from
  /// the real follow API (first page; at most 20 each). Null on error.
  Future<(int, int)?> _requestCounts() async {
    final follow = ref.read(followRepoProvider);
    final (sent, received) = await (
      follow.getRequests(FollowDirection.outgoing),
      follow.getRequests(FollowDirection.incoming),
    ).wait;
    if (sent.isRight || received.isRight) return null;
    return (sent.getLeft().items.length, received.getLeft().items.length);
  }

  /// The summary is mocked: the circle's people come from the real follow
  /// API instead. People the user follows first, then followers the user
  /// doesn't follow back. Reads up to [_maxPages] pages of each.
  /// Null on error.
  Future<List<CircleFriend>?> _realFriends() async {
    final follow = ref.read(followRepoProvider);
    final following = <FollowedUser>[];
    final followers = <Follower>[];
    String? cursor;
    for (var i = 0; i < _maxPages; i++) {
      final page = await follow.getFollowing(cursor: cursor);
      if (page.isRight) return null;
      following.addAll(page.getLeft().items);
      cursor = page.getLeft().nextCursor;
      if (cursor == null) break;
    }
    cursor = null;
    for (var i = 0; i < _maxPages; i++) {
      final page = await follow.getFollowers(cursor: cursor);
      if (page.isRight) return null;
      followers.addAll(page.getLeft().items);
      cursor = page.getLeft().nextCursor;
      if (cursor == null) break;
    }

    // /me/following sends only "sharedCardCount": GET /users/{id}/cards for
    // everyone who shares at least one card (in parallel). A failed call
    // keeps the count, so the friend still shows "N cards".
    final cardsById = <String, List<CreditCard>>{};
    await [
      for (final f in following)
        if (f.cards.isEmpty && f.cardCount > 0)
          follow.getUserCards(f.user.id).then((r) {
            if (r.isLeft) cardsById[f.user.id] = r.getLeft();
          }),
    ].wait;

    final followerIds = {for (final f in followers) f.user.id};
    final followingIds = {for (final f in following) f.user.id};
    return [
      for (final f in following)
        _friendOf(
          f.user,
          cards: cardsById[f.user.id] ?? f.cards,
          cardCount: f.cardCount,
          youFollow: true,
          followsYou: followerIds.contains(f.user.id),
        ),
      for (final f in followers)
        if (!followingIds.contains(f.user.id))
          _friendOf(f.user, youFollow: false, followsYou: true),
    ];
  }

  static const _maxPages = 5;

  static CircleFriend _friendOf(
    CirclePerson p, {
    List<CreditCard> cards = const [],
    int? cardCount,
    required bool youFollow,
    required bool followsYou,
  }) => CircleFriend(
    id: p.id,
    name: p.displayName,
    username: p.username,
    photoUrl: p.photoUrl,
    cards: cards,
    cardCount: cardCount,
    youFollow: youFollow,
    followsYou: followsYou,
  );

  /// A follow request was sent / cancelled / answered: GET the circle and
  /// GET /me/journey again so Home is up to date. Waits a moment so a run
  /// of taps (Follow, Follow, Follow ...) makes one refresh.
  void refreshSoon() {
    _refreshDebounce?.cancel();
    _refreshDebounce = Timer(const Duration(milliseconds: 800), () {
      if (!ref.mounted) return;
      load();
      ref.read(journeyProvider.notifier).load();
    });
  }

  /// "Swipe to enter CardCircle". true when saved.
  Future<bool> completeSetup() async {
    final result = await _repo.completeSetup();
    if (!ref.mounted) return false;
    if (result.isRight) {
      MessageUtils().showErrorMessage(result.getRight().message);
      return false;
    }
    await load();
    return true;
  }
}

/// autoDispose: fresh state after logout / next login.
final circleProvider =
    NotifierProvider.autoDispose<CircleNotifier, CircleState>(
      CircleNotifier.new,
    );
