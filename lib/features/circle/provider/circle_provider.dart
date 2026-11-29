import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/message_utils.dart' show MessageUtils;
import '../domain/repo/circle_repo.dart';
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

  @override
  CircleState build() {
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
      (summary) => state = CircleState(isLoaded: true, summary: summary),
      (error) {
        state = CircleState(isLoaded: true, summary: state.summary);
        MessageUtils().showErrorMessage(error.message);
      },
    );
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
