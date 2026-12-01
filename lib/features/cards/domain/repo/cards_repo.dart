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
/// - [MockCardsRepo] in-memory data
/// Switch with AppConstants.mockCardsApi / AppConstants.mockGmailApi.
abstract class CardsRepo {
  /// The user's wallet (GET /me/cards).
  Future<Either<List<CreditCard>, ApiError>> getMyCards();

  /// Add cards to the wallet by option id (POST /me/cards).
  /// Returns the added cards as the server saved them.
  Future<Either<List<CreditCard>, ApiError>> addCards(List<String> cardIds);

  /// Remove one card from the wallet (DELETE /me/cards/{id}).
  Future<Either<bool, ApiError>> removeCard(String cardId);

  /// "Search bank or card" (GET /cards/search).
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
  /// [gmailMock]: Gmail import calls go here while that API isn't ready.
  ApiCardsRepo(this._service, {this._gmailMock});
  final CardsService _service;
  final CardsRepo? _gmailMock;

  /// data: { "data": [ ... ] }
  static List<CreditCard> _cards(Map<String, dynamic> json) =>
      listOf(dataOf(json), 'data').map(CreditCard.fromJson).toList();

  static GmailImport _import(Map<String, dynamic> json) =>
      GmailImport.fromJson(dataOf(json));

  @override
  Future<Either<List<CreditCard>, ApiError>> getMyCards() =>
      apiCall(_service.getMyCards, _cards);

  @override
  Future<Either<List<CreditCard>, ApiError>> addCards(
    List<String> cardIds,
  ) async {
    // The API takes numeric ids. Non-numeric ids only come from mock data
    // (e.g. the mock Gmail import) and can't be saved, so they are skipped.
    final ids = cardIds.map(int.tryParse).whereType<int>().toList();
    if (ids.isEmpty) return Either.left(const []);
    return apiCall(() => _service.addCards(ids), _cards);
  }

  @override
  Future<Either<bool, ApiError>> removeCard(String cardId) =>
      apiCall(() => _service.removeCard(cardId), (_) => true);

  @override
  Future<Either<List<CreditCard>, ApiError>> searchCatalog(String query) =>
      apiCall(
        () => _service.searchCards(query),
        // Hide cards / variants already in the wallet ("held": true).
        (json) => _cards(json).map((c) => c.withoutHeld()).nonNulls.toList(),
      );

  @override
  Future<Either<GmailImport, ApiError>> connectGmail(String authCode) =>
      _gmailMock?.connectGmail(authCode) ??
      apiCall(() => _service.connectGmail(authCode), _import);

  @override
  Future<Either<GmailImport, ApiError>> getGmailImport() =>
      _gmailMock?.getGmailImport() ?? apiCall(_service.getGmailImport, _import);

  @override
  Future<Either<bool, ApiError>> notifyWhenGmailDone() =>
      _gmailMock?.notifyWhenGmailDone() ??
      apiCall(_service.notifyWhenGmailDone, (_) => true);

  @override
  Future<Either<bool, ApiError>> disconnectGmail() =>
      _gmailMock?.disconnectGmail() ??
      apiCall(_service.disconnectGmail, (_) => true);
}

final cardsRepoProvider = Provider<CardsRepo>((ref) {
  if (AppConstants.mockCardsApi) return MockCardsRepo();
  return ApiCardsRepo(
    ref.read(cardsServiceProvider),
    gmailMock: AppConstants.mockGmailApi ? MockCardsRepo() : null,
  );
});
