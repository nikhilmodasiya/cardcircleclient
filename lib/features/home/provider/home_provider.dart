import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../cards/provider/cards_provider.dart';
import '../../circle/provider/circle_provider.dart';
import 'journey_provider.dart';

/// Everything the Home tab shows.
class HomeState {
  const HomeState({
    this.isLoading = false,
    this.cardCount = 0,
    this.hasCircle = false,
    this.allSetDismissed = false,
  });

  final bool isLoading; // first journey load still running
  final int cardCount; // cards in the user's wallet
  final bool hasCircle; // step 2 done or skipped
  final bool allSetDismissed; // "You're all set" banner closed

  bool get hasCards => cardCount > 0; // step 1 done

  /// Any step left -> show "Let's set up your CardCircle".
  bool get showSetup => !hasCards || !hasCircle;

  /// Both steps done and the banner not closed yet.
  bool get showAllSet => !showSetup && !allSetDismissed;

  /// For the "0/2" ring.
  int get stepsDone => (hasCards ? 1 : 0) + (hasCircle ? 1 : 0);

  HomeState copyWith({bool? allSetDismissed}) => HomeState(
    isLoading: isLoading,
    cardCount: cardCount,
    hasCircle: hasCircle,
    allSetDismissed: allSetDismissed ?? this.allSetDismissed,
  );
}

/// Steps come from GET /me/journey. If that call fails, falls back to the
/// wallet / circle the app already has.
class HomeNotifier extends Notifier<HomeState> {
  @override
  HomeState build() {
    final journey = ref.watch(journeyProvider);
    final setup = journey.journey?.setup;

    final localCards = ref.watch(cardsProvider.select((s) => s.myCards.length));
    final localCircle = ref.watch(circleProvider.select((s) => s.isSetUp));
    final cardsLoaded = ref.watch(cardsProvider.select((s) => s.isLoaded));
    final circleLoaded = ref.watch(circleProvider.select((s) => s.isLoaded));

    final cardsStep = setup?.step(JourneyStep.cards);
    final circleStep = setup?.step(JourneyStep.circle);

    return HomeState(
      isLoading:
          !journey.isLoaded ||
          (setup == null && (!cardsLoaded || !circleLoaded)),
      cardCount: cardsStep == null
          ? localCards
          : (cardsStep.isDone ? cardsStep.count : 0),
      // Done or skipped on the server (follow / invite, or the Done / Skip
      // mark). The local circle covers the mocked circle API.
      hasCircle:
          (circleStep?.isDone ?? false) ||
          (circleStep?.isSkipped ?? false) ||
          localCircle,
      // Closed on the server, or in this session (kept across rebuilds).
      allSetDismissed:
          (setup?.dismissed ?? false) ||
          (stateOrNull?.allSetDismissed ?? false),
    );
  }

  /// "Close" on the "You're all set" banner: hidden at once, saved on the
  /// server as `setup_panel: dismissed` (comes back as `setup.dismissed`).
  void dismissAllSet() {
    state = state.copyWith(allSetDismissed: true);
    ref.read(journeyProvider.notifier).dismissSetupPanel();
  }
}

/// autoDispose: fresh state after logout / next login.
final homeProvider = NotifierProvider.autoDispose<HomeNotifier, HomeState>(
  HomeNotifier.new,
);
