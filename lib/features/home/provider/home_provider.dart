import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Everything the Home tab shows.
class HomeState {
  const HomeState({this.hasCards = false, this.hasCircle = false});

  final bool hasCards; // step 1 done: user added at least one card
  final bool hasCircle; // step 2 done: user added at least one person

  /// New user with no cards -> show "Let's set up your CardCircle".
  bool get showSetup => !hasCards;

  /// For the "0/2" ring.
  int get stepsDone => (hasCards ? 1 : 0) + (hasCircle ? 1 : 0);

  HomeState copyWith({bool? hasCards, bool? hasCircle}) => HomeState(
    hasCards: hasCards ?? this.hasCards,
    hasCircle: hasCircle ?? this.hasCircle,
  );
}

class HomeNotifier extends Notifier<HomeState> {
  @override
  HomeState build() => const HomeState(); // new user: nothing set up yet

  // TODO: call these from the cards / circle APIs when they are ready.
  void setHasCards(bool value) => state = state.copyWith(hasCards: value);
  void setHasCircle(bool value) => state = state.copyWith(hasCircle: value);
}

/// autoDispose: fresh state after logout / next login.
final homeProvider = NotifierProvider.autoDispose<HomeNotifier, HomeState>(
  HomeNotifier.new,
);
