import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../cards/provider/cards_provider.dart';
import '../../circle/provider/circle_provider.dart';

/// Everything the Home tab shows.
class HomeState {
  const HomeState({
    this.isLoading = false,
    this.cardCount = 0,
    this.hasCircle = false,
    this.allSetDismissed = false,
  });

  final bool isLoading; // first cards / circle load still running
  final int cardCount; // cards in the user's wallet
  final bool hasCircle; // step 2 done ("Swipe to enter CardCircle")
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

class HomeNotifier extends Notifier<HomeState> {
  @override
  HomeState build() {
    final cardCount = ref.watch(cardsProvider.select((s) => s.myCards.length));
    final hasCircle = ref.watch(circleProvider.select((s) => s.isSetUp));
    final cardsLoaded = ref.watch(cardsProvider.select((s) => s.isLoaded));
    final circleLoaded = ref.watch(circleProvider.select((s) => s.isLoaded));
    return HomeState(
      isLoading: !cardsLoaded || !circleLoaded,
      cardCount: cardCount,
      hasCircle: hasCircle,
      // Keep the banner closed when cards / circle change later.
      allSetDismissed: stateOrNull?.allSetDismissed ?? false,
    );
  }

  /// "Close" on the "You're all set" banner.
  /// TODO: remember on the server so it doesn't come back after a restart.
  void dismissAllSet() => state = state.copyWith(allSetDismissed: true);
}

/// autoDispose: fresh state after logout / next login.
final homeProvider = NotifierProvider.autoDispose<HomeNotifier, HomeState>(
  HomeNotifier.new,
);
