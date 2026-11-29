import '../../../app/app_constants.dart' show AppConstants;
import '../../../core/error/api_error.dart';
import '../../../core/utils/either.dart';
import '../../cards/models/credit_card.dart';
import '../domain/repo/best_card_repo.dart';
import '../models/store.dart';
import 'mock_stores.dart';

/// Works out the best card on the phone until the API does it.
/// Delete this file (and mock_stores.dart) once
/// AppConstants.mockBestCardApi is false for good.
class MockBestCardRepo implements BestCardRepo {
  MockBestCardRepo(this._availableCards);

  /// (card, owner name) for the user's cards (owner null) + friends' cards.
  final List<(CreditCard, String?)> Function() _availableCards;

  @override
  Future<Either<List<StoreMatch>, ApiError>> getBestCards(String query) async {
    final cards = _availableCards();
    await Future<void>.delayed(AppConstants.mockDelay);

    final q = query.trim();
    final stores = MockStores.all.where(
      (s) => q.isEmpty ? s.isPopular : s.store.matches(q),
    );

    return Either.left([for (final s in stores) _best(s, cards)]);
  }

  StoreMatch _best(MockStore s, List<(CreditCard, String?)> cards) {
    StoreMatch best = StoreMatch(store: s.store);
    for (final (card, owner) in cards) {
      final rate = s.rateFor(card.id);
      if (rate > best.rate) {
        best = StoreMatch(
          store: s.store,
          card: card,
          rate: rate,
          ownerName: owner,
        );
      }
    }
    return best;
  }
}
