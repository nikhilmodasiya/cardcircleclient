import 'package:flutter/material.dart' show Color;

import '../../../core/utils/json_utils.dart';

/// Card networks the user can pick in the "VISA Classic" chip.
enum CardNetwork {
  visa('visa', 'VISA'),
  mastercard('mastercard', 'Mastercard'),
  rupay('rupay', 'RuPay'),
  amex('amex', 'Amex'),
  diners('diners', 'Diners');

  const CardNetwork(this.key, this.label);
  final String key; // API value
  final String label; // shown in the chip

  static CardNetwork fromKey(Object? key) => values.firstWhere(
    (n) => n.key == '$key'.toLowerCase(),
    orElse: () => CardNetwork.visa,
  );
}

/// Extra drawing on top of the card colour (see CardArt).
enum CardPattern {
  plain,
  waves,
  arc,
  stripes,
  lines;

  static CardPattern fromKey(Object? key) => values.firstWhere(
    (p) => p.name == '$key'.toLowerCase(),
    orElse: () => CardPattern.plain,
  );
}

/// How a card looks when there is no [CreditCard.imageUrl]:
/// a 2-colour gradient + an optional pattern.
///
/// API: { "colors": ["#0B1D5C", "#2C4FD8"], "pattern": "waves",
///        "accent": "#557FA8FF" }
class CardDesign {
  const CardDesign({
    required this.colors,
    this.pattern = CardPattern.plain,
    this.accent = const Color(0x33FFFFFF),
  });

  final List<Color> colors;
  final CardPattern pattern;
  final Color accent; // pattern colour

  static const fallback = CardDesign(
    colors: [Color(0xFF1D2430), Color(0xFF3A4352)],
  );

  factory CardDesign.fromJson(Map<String, dynamic>? json) {
    if (json == null) return fallback;
    final colors = ((json['colors'] as List?) ?? const [])
        .map((c) => JsonUtils.toColor(c, fallback.colors.first))
        .toList();
    return CardDesign(
      colors: colors.length >= 2 ? colors : fallback.colors,
      pattern: CardPattern.fromKey(json['pattern']),
      accent: JsonUtils.toColor(json['accent'], fallback.accent),
    );
  }

  Map<String, dynamic> toJson() => {
    'colors': colors.map(JsonUtils.fromColor).toList(),
    'pattern': pattern.name,
    'accent': JsonUtils.fromColor(accent),
  };
}

/// Where a card in the user's list came from.
enum CardSource {
  gmail,
  manual;

  static CardSource fromKey(Object? key) =>
      '$key'.toLowerCase() == 'gmail' ? CardSource.gmail : CardSource.manual;
}

/// A credit card product (name + bank). Never the card number.
///
/// API (catalog item or one of the user's cards):
/// { "id": "hdfc-millennia", "name": "Millennia", "bank": "HDFC Bank",
///   "imageUrl": null, "design": {...}, "network": "visa",
///   "variant": "Classic", "variants": ["Classic", "Gold"], "source": "gmail" }
class CreditCard {
  const CreditCard({
    required this.id,
    required this.name,
    required this.bank,
    required this.design,
    this.imageUrl,
    this.network = CardNetwork.visa,
    this.variant = 'Classic',
    this.variants = defaultVariants,
    this.source = CardSource.manual,
  });

  static const defaultVariants = ['Classic', 'Gold', 'Platinum', 'Signature'];

  final String id; // catalog id
  final String name; // "Millennia"
  final String bank; // "HDFC Bank"
  final CardDesign design; // used when imageUrl is null
  final String? imageUrl; // card artwork from the server
  final CardNetwork network;
  final String variant; // "Classic"
  final List<String> variants; // options for the variant picker
  final CardSource source;

  factory CreditCard.fromJson(Map<String, dynamic> json) {
    final variants = ((json['variants'] as List?) ?? const [])
        .map((v) => '$v')
        .toList();
    return CreditCard(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      bank: json['bank']?.toString() ?? '',
      imageUrl: JsonUtils.toStr(json['imageUrl']),
      design: CardDesign.fromJson(
        (json['design'] as Map?)?.cast<String, dynamic>(),
      ),
      network: CardNetwork.fromKey(json['network']),
      variant: JsonUtils.toStr(json['variant']) ?? 'Classic',
      variants: variants.isEmpty ? defaultVariants : variants,
      source: CardSource.fromKey(json['source']),
    );
  }

  /// Body item for "save my cards" (PUT /cards/me).
  Map<String, dynamic> toSaveJson() => {
    'cardId': id,
    'network': network.key,
    'variant': variant,
    'source': source.name,
  };

  CreditCard copyWith({
    CardNetwork? network,
    String? variant,
    CardSource? source,
  }) => CreditCard(
    id: id,
    name: name,
    bank: bank,
    design: design,
    imageUrl: imageUrl,
    network: network ?? this.network,
    variant: variant ?? this.variant,
    variants: variants,
    source: source ?? this.source,
  );

  /// Search match on card name or bank ("hdfc", "mill"). Used by the mock.
  bool matches(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return false;
    return name.toLowerCase().contains(q) ||
        bank.toLowerCase().contains(q) ||
        '$bank $name'.toLowerCase().contains(q);
  }
}
