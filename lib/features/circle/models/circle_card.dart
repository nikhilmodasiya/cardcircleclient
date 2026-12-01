import '../../cards/models/credit_card.dart';
import 'circle_person.dart';

/// One card on the "Your circle" Cards tab: a card and every friend who
/// shares it.
class CircleCard {
  const CircleCard({required this.card, required this.holders});

  final CreditCard card;
  final List<CircleFriend> holders;

  /// Groups the friends' cards by card, most-held first.
  static List<CircleCard> fromFriends(List<CircleFriend> friends) {
    final byKey = <String, CircleCard>{};
    for (final friend in friends) {
      for (final card in friend.cards) {
        final key = keyOf(card);
        final entry = byKey[key];
        if (entry == null) {
          byKey[key] = CircleCard(card: card, holders: [friend]);
        } else if (!entry.holders.any((f) => f.id == friend.id)) {
          entry.holders.add(friend);
        }
      }
    }
    return byKey.values.toList()
      ..sort((a, b) => b.holders.length.compareTo(a.holders.length));
  }

  /// Same card product: same id, else same name + bank.
  static String keyOf(CreditCard c) => c.id.isNotEmpty
      ? c.id
      : '${c.name.toLowerCase()}|${c.bank.toLowerCase()}';

  /// True when [wallet] (the user's cards) has [card] too.
  static bool isHeldIn(List<CreditCard> wallet, CreditCard card) {
    final name = card.name.toLowerCase();
    final bank = card.bank.toLowerCase();
    return wallet.any(
      (w) =>
          w.hasId(card.id) ||
          (w.name.toLowerCase() == name && w.bank.toLowerCase() == bank),
    );
  }

  bool matches(String q) =>
      card.name.toLowerCase().contains(q) ||
      card.bank.toLowerCase().contains(q) ||
      holders.any((f) => f.name.toLowerCase().contains(q));
}
