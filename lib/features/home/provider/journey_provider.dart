import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/app_constants.dart' show AppConstants;
import '../../../core/utils/message_utils.dart' show MessageUtils;
import '../../cards/provider/cards_provider.dart';
import '../../circle/provider/circle_provider.dart';
import '../domain/repo/journey_repo.dart';
import '../models/journey.dart';

export '../models/journey.dart';

/// GET /me/journey: which Home setup steps are done.
class JourneyState {
  const JourneyState({this.isLoaded = false, this.journey});

  final bool isLoaded; // first load finished (ok or failed)
  final Journey? journey; // null until loaded, or when the first load failed
}

class JourneyNotifier extends Notifier<JourneyState> {
  final _marked = <String>{}; // sent in this session (no repeat calls)

  @override
  JourneyState build() {
    // The server's step status changes when the wallet / circle changes:
    // fetch again. Skips the first load of each (null -> value).
    ref.listen(
      cardsProvider.select((s) => s.isLoaded ? s.myCards.length : null),
      (prev, next) {
        if (prev != null && prev != next) load();
      },
    );
    if (!AppConstants.mockCircleApi) {
      ref.listen(circleProvider.select((s) => s.isLoaded ? s.isSetUp : null), (
        prev,
        next,
      ) {
        if (prev != null && prev != next) load();
      });
    }

    Future.microtask(load);
    return const JourneyState();
  }

  /// Keeps the last journey on screen while fetching (no spinner).
  Future<void> load() async {
    final result = await ref.read(journeyRepoProvider).getJourney();
    if (!ref.mounted) return;
    result.fold(
      (journey) => state = JourneyState(isLoaded: true, journey: journey),
      (error) {
        state = JourneyState(isLoaded: true, journey: state.journey);
        MessageUtils().showErrorMessage(error.message);
      },
    );
  }

  /// POST /me/journey/marks for a feature the user just saw / used, e.g.
  /// `ref.read(journeyProvider.notifier).markSeen(JourneyFeature.news)`.
  /// Sent once: skipped when the server already has it as explored.
  /// Silent: a failed mark is not worth an error snackbar.
  Future<void> markSeen(String key) async {
    final explored = state.journey?.features.any(
      (f) => f.key == key && f.isExplored,
    );
    if (explored == true || !_marked.add(key)) return;

    if (!await _mark(JourneyMark(key))) _marked.remove(key); // retry later
  }

  /// "Done" / "Skip" on a setup step, e.g. (JourneyStep.circle,
  /// JourneyMark.skipped). Shows the error; true when saved.
  Future<bool> markStep(String key, String markState) =>
      _mark(JourneyMark(key, state: markState), showError: true);

  /// "Close" on the Home setup panel ("You're all set"). Silent.
  Future<void> dismissSetupPanel() => _mark(
    const JourneyMark(JourneyMark.setupPanel, state: JourneyMark.dismissed),
  );

  /// POST /me/journey/marks. The response is the whole updated journey, so
  /// no GET after it.
  Future<bool> _mark(JourneyMark mark, {bool showError = false}) async {
    final result = await ref.read(journeyRepoProvider).mark([mark]);
    if (!ref.mounted) return false;
    return result.fold(
      (journey) {
        // Ignore an empty one.
        if (journey.setup.steps.isNotEmpty) {
          state = JourneyState(isLoaded: true, journey: journey);
        }
        return true;
      },
      (error) {
        if (showError) MessageUtils().showErrorMessage(error.message);
        return false;
      },
    );
  }
}

/// autoDispose: fresh state after logout / next login.
final journeyProvider =
    NotifierProvider.autoDispose<JourneyNotifier, JourneyState>(
      JourneyNotifier.new,
    );
