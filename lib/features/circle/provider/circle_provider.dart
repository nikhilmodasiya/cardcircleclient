import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/message_utils.dart' show MessageUtils;
import '../../../app/app_constants.dart' show AppConstants;
import '../../home/provider/journey_provider.dart';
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

  @override
  CircleState build() {
    ref.onDispose(() => _refreshDebounce?.cancel());
    Future.microtask(load);
    return const CircleState(isLoading: true);
  }

  Future<void> load() async {
    state = CircleState(
      isLoading: true,
      isLoaded: state.isLoaded,
      summary: state.summary,
    );
    final result = await _repo.getSummary();
    if (!ref.mounted) return;
    result.fold(
      (summary) async {
        state = CircleState(isLoaded: true, summary: summary);
        if (AppConstants.mockCircleApi) await _loadRequestCounts();
      },
      (error) {
        state = CircleState(isLoaded: true, summary: state.summary);
        MessageUtils().showErrorMessage(error.message);
      },
    );
  }

  /// The summary is mocked: take "requests pending" / "want to follow you"
  /// from the real follow API (first page; at most 20 each).
  Future<void> _loadRequestCounts() async {
    final follow = ref.read(followRepoProvider);
    final (sent, received) = await (
      follow.getRequests(FollowDirection.outgoing),
      follow.getRequests(FollowDirection.incoming),
    ).wait;
    if (!ref.mounted || sent.isRight || received.isRight) return;
    state = CircleState(
      isLoaded: true,
      summary: state.summary.withRequests(
        pending: sent.getLeft().items.length,
        incoming: received.getLeft().items.length,
      ),
    );
  }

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
