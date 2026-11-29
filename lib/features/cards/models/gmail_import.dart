import '../../../core/utils/json_utils.dart';
import 'credit_card.dart';

/// Gmail import: not connected -> reading inbox (0..100%) -> done.
enum GmailStatus {
  notConnected,
  scanning,
  done;

  static GmailStatus fromKey(Object? key) {
    switch ('$key'.toLowerCase()) {
      case 'scanning':
      case 'in_progress':
        return GmailStatus.scanning;
      case 'done':
      case 'completed':
        return GmailStatus.done;
      default:
        return GmailStatus.notConnected;
    }
  }
}

/// GET /cards/gmail/import (and POST /cards/gmail/connect)
/// -> data: { "status": "scanning", "progress": 29,
///            "cards": [ CreditCard, ... ] }
class GmailImport {
  const GmailImport({
    this.status = GmailStatus.notConnected,
    this.progress = 0,
    this.cards = const [],
  });

  final GmailStatus status;
  final double progress; // 0..1
  final List<CreditCard> cards; // found so far

  factory GmailImport.fromJson(Map<String, dynamic> data) {
    final cards = ((data['cards'] as List?) ?? const [])
        .whereType<Map>()
        .map((c) => CreditCard.fromJson(c.cast<String, dynamic>()))
        .map((c) => c.copyWith(source: CardSource.gmail))
        .toList();
    final percent = JsonUtils.toDouble(data['progress']);
    return GmailImport(
      status: GmailStatus.fromKey(data['status']),
      progress: (percent > 1 ? percent / 100 : percent).clamp(0.0, 1.0),
      cards: cards,
    );
  }
}
