import '../../../app/app_constants.dart' show AppConstants;
import '../../../core/error/api_error.dart';
import '../../../core/utils/either.dart';
import '../domain/repo/cards_repo.dart';
import '../models/credit_card.dart';
import '../models/gmail_import.dart';
import 'card_catalog.dart';

/// In-memory [CardsRepo] until the cards API is ready.
/// Delete this file (and card_catalog.dart) once AppConstants.mockCardsApi
/// is false for good.
class MockCardsRepo implements CardsRepo {
  List<CreditCard> _myCards = const [];
  DateTime? _gmailStartedAt;

  static const _scanTime = Duration(seconds: 7);
  static const _foundAt = [0.3, 0.5, 0.7, 0.9]; // progress per found card

  Future<void> _delay() => Future<void>.delayed(AppConstants.mockDelay);

  @override
  Future<Either<List<CreditCard>, ApiError>> getMyCards() async {
    await _delay();
    return Either.left(_myCards);
  }

  @override
  Future<Either<List<CreditCard>, ApiError>> saveMyCards(
    List<CreditCard> cards,
  ) async {
    await _delay();
    _myCards = List.unmodifiable(cards);
    return Either.left(_myCards);
  }

  @override
  Future<Either<List<CreditCard>, ApiError>> searchCatalog(String query) async {
    await _delay();
    return Either.left(CardCatalog.search(query));
  }

  @override
  Future<Either<GmailImport, ApiError>> connectGmail(String authCode) async {
    await _delay();
    _gmailStartedAt = DateTime.now();
    return Either.left(const GmailImport(status: GmailStatus.scanning));
  }

  /// Progress grows with the time since connect; cards show up on the way.
  @override
  Future<Either<GmailImport, ApiError>> getGmailImport() async {
    final started = _gmailStartedAt;
    if (started == null) return Either.left(const GmailImport());
    final elapsed = DateTime.now().difference(started).inMilliseconds;
    final progress = (elapsed / _scanTime.inMilliseconds).clamp(0.0, 1.0);
    final cards = [
      for (var i = 0; i < _foundAt.length; i++)
        if (progress >= _foundAt[i])
          CardCatalog.gmailFound[i].copyWith(source: CardSource.gmail),
    ];
    return Either.left(
      GmailImport(
        status: progress >= 1 ? GmailStatus.done : GmailStatus.scanning,
        progress: progress,
        cards: cards,
      ),
    );
  }

  @override
  Future<Either<bool, ApiError>> notifyWhenGmailDone() async =>
      Either.left(true);

  @override
  Future<Either<bool, ApiError>> disconnectGmail() async {
    await _delay();
    _gmailStartedAt = null;
    return Either.left(true);
  }
}
