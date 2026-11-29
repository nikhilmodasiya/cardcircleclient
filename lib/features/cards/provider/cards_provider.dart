import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/message_utils.dart' show MessageUtils;
import '../domain/repo/cards_repo.dart';
import '../models/credit_card.dart';

/// Everything the Cards tab shows + the user's wallet (used by Home too).
class CardsState {
  const CardsState({
    this.isLoading = false,
    this.isLoaded = false,
    this.myCards = const [],
  });

  final bool isLoading; // spinner while the list of cards load
  final bool isLoaded; // first load finished (ok or failed)
  final List<CreditCard> myCards; // cards the user added (wallet)

  bool get hasCards => myCards.isNotEmpty;

  CardsState copyWith({
    bool? isLoading,
    bool? isLoaded,
    List<CreditCard>? myCards,
  }) => CardsState(
    isLoading: isLoading ?? this.isLoading,
    isLoaded: isLoaded ?? this.isLoaded,
    myCards: myCards ?? this.myCards,
  );
}

class CardsNotifier extends Notifier<CardsState> {
  CardsRepo get _repo => ref.read(cardsRepoProvider);

  @override
  CardsState build() {
    Future.microtask(load);
    return const CardsState(isLoading: true);
  }

  /// GET the wallet.
  Future<void> load() async {
    state = state.copyWith(isLoading: true);
    final result = await _repo.getMyCards();
    if (!ref.mounted) return;
    result.fold((cards) => state = CardsState(isLoaded: true, myCards: cards), (
      error,
    ) {
      state = state.copyWith(isLoading: false, isLoaded: true);
      MessageUtils().showErrorMessage(error.message);
    });
  }

  /// Save the whole list ("Done" on Add your cards). true when saved.
  Future<bool> save(List<CreditCard> cards) async {
    final result = await _repo.saveMyCards(cards);
    if (!ref.mounted) return false;
    return result.fold(
      (saved) {
        state = state.copyWith(myCards: List.unmodifiable(saved));
        return true;
      },
      (error) {
        MessageUtils().showErrorMessage(error.message);
        return false;
      },
    );
  }

  /// Adds cards that are not in the wallet yet (Gmail scan finished later).
  Future<bool> addCards(List<CreditCard> cards) {
    final ids = state.myCards.map((c) => c.id).toSet();
    return save([...state.myCards, ...cards.where((c) => !ids.contains(c.id))]);
  }
}

/// autoDispose: fresh state after logout / next login.
final cardsProvider = NotifierProvider.autoDispose<CardsNotifier, CardsState>(
  CardsNotifier.new,
);
