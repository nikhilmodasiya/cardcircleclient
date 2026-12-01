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
    result.fold(
      (cards) =>
          state = CardsState(isLoaded: true, myCards: List.unmodifiable(cards)),
      (error) {
        state = state.copyWith(isLoading: false, isLoaded: true);
        MessageUtils().showErrorMessage(error.message);
      },
    );
  }

  /// "Done" on Add your cards.
  /// [added] -> one POST /me/cards, [removedIds] -> DELETE /me/cards/{id}
  /// each. No GET afterwards: the wallet is updated from the responses.
  /// true when everything saved.
  Future<bool> applyChanges({
    List<CreditCard> added = const [],
    Set<String> removedIds = const {},
  }) async {
    final results = await Future.wait([
      _add(added),
      for (final id in removedIds) removeCard(id),
    ]);
    if (!ref.mounted) return false;
    return results.every((ok) => ok);
  }

  /// Adds cards that are not in the wallet yet (e.g. Gmail scan finished).
  Future<bool> addCards(List<CreditCard> cards) => _add(cards);

  Future<bool> _add(List<CreditCard> cards) async {
    final walletIds = state.myCards.map((c) => c.id).toSet();
    final toAdd = cards.where((c) => !walletIds.contains(c.id)).toList();
    if (toAdd.isEmpty) return true;

    final result = await _repo.addCards(toAdd.map((c) => c.id).toList());
    if (!ref.mounted) return false;
    return result.fold(
      (saved) {
        final ids = state.myCards.map((c) => c.id).toSet();
        // Keep the source ("Found in Gmail") the screen knew about.
        final sourceOf = {for (final c in toAdd) c.id: c.source};
        state = state.copyWith(
          myCards: List.unmodifiable([
            ...state.myCards,
            for (final c in saved)
              if (ids.add(c.id)) c.copyWith(source: sourceOf[c.id] ?? c.source),
          ]),
        );
        return true;
      },
      (error) {
        MessageUtils().showErrorMessage(error.message);
        return false;
      },
    );
  }

  /// DELETE /me/cards/{id} and drop it from the wallet. true when removed.
  Future<bool> removeCard(String id) async {
    final result = await _repo.removeCard(id);
    if (!ref.mounted) return false;
    return result.fold(
      (_) {
        state = state.copyWith(
          myCards: List.unmodifiable(state.myCards.where((c) => c.id != id)),
        );
        return true;
      },
      (error) {
        MessageUtils().showErrorMessage(error.message);
        return false;
      },
    );
  }
}

/// autoDispose: fresh state after logout / next login.
final cardsProvider = NotifierProvider.autoDispose<CardsNotifier, CardsState>(
  CardsNotifier.new,
);
