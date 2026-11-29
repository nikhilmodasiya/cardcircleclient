import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/app_constants.dart' show AppConstants;
import '../../../../core/error/api_error.dart';
import '../../../../core/network/api_call.dart';
import '../../../../core/utils/either.dart';
import '../../../cards/provider/cards_provider.dart';
import '../../../circle/provider/circle_provider.dart';
import '../../data/mock_best_card_repo.dart';
import '../../models/store.dart';
import '../services/best_card_service.dart';

/// REPO for "Best card for the bill". Never throws.
/// Switch real / mock with AppConstants.mockBestCardApi.
abstract class BestCardRepo {
  /// Best card per store across the user's and the circle's cards.
  /// Empty [query] -> popular stores.
  Future<Either<List<StoreMatch>, ApiError>> getBestCards(String query);
}

class ApiBestCardRepo implements BestCardRepo {
  ApiBestCardRepo(this._service);
  final BestCardService _service;

  @override
  Future<Either<List<StoreMatch>, ApiError>> getBestCards(String query) =>
      apiCall(
        () => _service.getBestCards(query),
        (json) =>
            listOf(dataOf(json), 'matches').map(StoreMatch.fromJson).toList(),
      );
}

final bestCardRepoProvider = Provider<BestCardRepo>((ref) {
  if (AppConstants.mockBestCardApi) {
    return MockBestCardRepo(
      () => [
        for (final c in ref.read(cardsProvider).myCards) (c, null),
        for (final f in ref.read(circleProvider).friends)
          for (final c in f.cards) (c, f.name),
      ],
    );
  }
  return ApiBestCardRepo(ref.read(bestCardServiceProvider));
});
