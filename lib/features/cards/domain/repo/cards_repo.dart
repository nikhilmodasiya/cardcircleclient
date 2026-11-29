import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/app_constants.dart' show AppConstants;
import '../../../../core/error/api_error.dart';
import '../../../../core/network/api_call.dart';
import '../../../../core/utils/either.dart';
import '../../data/mock_cards_repo.dart';
import '../../models/credit_card.dart';
import '../../models/gmail_import.dart';
import '../services/cards_service.dart';

/// REPO = what the app needs from the cards API. Never throws:
///   Either.left(model) on success, Either.right(ApiError) on error.
///
/// Two implementations:
/// - [ApiCardsRepo]  real API (via [CardsService])
/// - [MockCardsRepo] in-memory data until the API is ready
/// Switch with AppConstants.mockCardsApi.
abstract class CardsRepo {
  /// The user's wallet.
  Future<Either<List<CreditCard>, ApiError>> getMyCards();

  /// Replace the wallet with [cards]. Returns the saved list.
  Future<Either<List<CreditCard>, ApiError>> saveMyCards(
    List<CreditCard> cards,
  );

  /// "Search bank or card".
  Future<Either<List<CreditCard>, ApiError>> searchCatalog(String query);

  /// Start the Gmail import with the Google auth code.
  Future<Either<GmailImport, ApiError>> connectGmail(String authCode);

  /// Progress + cards found so far (polled while scanning).
  Future<Either<GmailImport, ApiError>> getGmailImport();

  /// Ask the server to send a push when the import finishes.
  Future<Either<bool, ApiError>> notifyWhenGmailDone();

  Future<Either<bool, ApiError>> disconnectGmail();
}

class ApiCardsRepo implements CardsRepo {
  ApiCardsRepo(this._service);
  final CardsService _service;

  static List<CreditCard> _cards(Map<String, dynamic> json) =>
      listOf(dataOf(json), 'cards').map(CreditCard.fromJson).toList();

  static GmailImport _import(Map<String, dynamic> json) =>
      GmailImport.fromJson(dataOf(json));

  @override
  Future<Either<List<CreditCard>, ApiError>> getMyCards() =>
      apiCall(_service.getMyCards, _cards);

  @override
  Future<Either<List<CreditCard>, ApiError>> saveMyCards(
    List<CreditCard> cards,
  ) => apiCall(
    () => _service.saveMyCards(cards.map((c) => c.toSaveJson()).toList()),
    _cards,
  );

  @override
  Future<Either<List<CreditCard>, ApiError>> searchCatalog(String query) =>
      apiCall(() => _service.searchCatalog(query), _cards);

  @override
  Future<Either<GmailImport, ApiError>> connectGmail(String authCode) =>
      apiCall(() => _service.connectGmail(authCode), _import);

  @override
  Future<Either<GmailImport, ApiError>> getGmailImport() =>
      apiCall(_service.getGmailImport, _import);

  @override
  Future<Either<bool, ApiError>> notifyWhenGmailDone() =>
      apiCall(_service.notifyWhenGmailDone, (_) => true);

  @override
  Future<Either<bool, ApiError>> disconnectGmail() =>
      apiCall(_service.disconnectGmail, (_) => true);
}

final cardsRepoProvider = Provider<CardsRepo>((ref) {
  if (AppConstants.mockCardsApi) return MockCardsRepo();
  return ApiCardsRepo(ref.read(cardsServiceProvider));
});
