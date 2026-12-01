import 'package:flutter/material.dart' show Color;

import '../../../app/app_colors.dart' show AppColors;
import '../../../core/utils/json_utils.dart';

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
    this.accent = AppColors.cardPatternAccent,
  });

  final List<Color> colors;
  final CardPattern pattern;
  final Color accent; // pattern colour

  static const fallback = CardDesign(colors: AppColors.cardFallbackGradient);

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

/// Colour of a [CardTag] chip.
enum TagTone {
  green,
  blue,
  orange,
  purple;

  static TagTone fromKey(Object? key) => values.firstWhere(
    (t) => t.name == '$key'.toLowerCase(),
    orElse: () => TagTone.green,
  );
}

/// Small chip under a card on a friend's profile ("5% utilities",
/// "Most used").
///
/// API: { "label": "Most used", "tone": "orange", "icon": "star" }
/// TODO: confirm the shape with the backend.
class CardTag {
  const CardTag(this.label, {this.tone = TagTone.green, this.starred = false});

  final String label;
  final TagTone tone;
  final bool starred; // ★ before the label

  factory CardTag.fromJson(Map<String, dynamic> json) => CardTag(
    json['label']?.toString() ?? '',
    tone: TagTone.fromKey(json['tone']),
    starred: json['icon'] == 'star',
  );
}

/// Card network + its tier, e.g. "Visa Signature".
///
/// API: { "slug": "visa", "name": "Visa", "label": "Visa",
///        "variant": "Signature", "logoUrl": "https://..." }
class CardNetwork {
  const CardNetwork({
    this.slug = '',
    this.label = '',
    this.variant,
    this.logoUrl,
  });

  final String slug; // "visa"
  final String label; // "Visa"
  final String? variant; // "Signature"
  final String? logoUrl;

  static const none = CardNetwork();

  bool get isKnown => label.isNotEmpty;

  /// "Visa Signature"
  String get display => [label, ?variant].join(' ').trim();

  /// Accepts the API object, or a plain "visa" string (older mock shape).
  factory CardNetwork.fromJson(Object? json) {
    if (json is Map) {
      final m = json.cast<String, dynamic>();
      return CardNetwork(
        slug: JsonUtils.toStr(m['slug']) ?? '',
        label: JsonUtils.toStr(m['label']) ?? JsonUtils.toStr(m['name']) ?? '',
        variant: JsonUtils.toStr(m['variant']),
        logoUrl: JsonUtils.toStr(m['logoUrl']),
      );
    }
    final s = JsonUtils.toStr(json);
    return s == null ? none : CardNetwork(slug: s.toLowerCase(), label: s);
  }
}

/// One way a card is issued (network + tier). Its [id] is the id the API
/// adds / removes (POST /me/cards, DELETE /me/cards/{id}).
///
/// API: { "id": 606, "variant": null, "imageUrl": "...",
///        "imageIsCardSpecific": false, "network": CardNetwork, "held": false }
class CardOption {
  const CardOption({
    required this.id,
    this.network = CardNetwork.none,
    this.imageUrl,
    this.imageIsCardSpecific = false,
    this.held = false,
  });

  final String id;
  final CardNetwork network;
  final String? imageUrl;
  final bool imageIsCardSpecific; // false = generic bank artwork
  final bool held; // already in the user's wallet (server side)

  factory CardOption.fromJson(Map<String, dynamic> json) => CardOption(
    id: json['id']?.toString() ?? '',
    network: CardNetwork.fromJson(json['network']),
    imageUrl: JsonUtils.toStr(json['imageUrl']),
    imageIsCardSpecific: json['imageIsCardSpecific'] == true,
    held: json['held'] == true,
  );
}

/// A credit card product (name + bank). Never the card number.
///
/// Parses both API shapes:
/// - search result (GET /cards/search):
///   { "name", "cardType", "issuer": {...}, "imageUrl", "held",
///     "options": [CardOption] }
///   -> [id] / [network] / [imageUrl] come from the first option; the user
///      can switch to another option in the network sheet.
/// - wallet item (GET / POST /me/cards):
///   { "card": { "id", "name", "cardType", "variant", "imageUrl",
///               "issuer": {...}, "network": {...}, "status" },
///     "nickname", "addedAt" }
class CreditCard {
  const CreditCard({
    required this.id,
    required this.name,
    required this.bank,
    this.design = CardDesign.fallback,
    this.imageUrl,
    this.imageIsCardSpecific = false,
    this.bankLogoUrl,
    this.cardType,
    this.network = CardNetwork.none,
    this.variant,
    this.options = const [],
    this.held = false,
    this.source = CardSource.manual,
    this.tags = const [],
    this.applyUrl,
  });

  final String id; // option id (what the API adds / removes)
  final String name; // "Infinia-Metal"
  final String bank; // "HDFC Bank"
  final CardDesign design; // used when imageUrl is null / fails
  final String? imageUrl; // card artwork from the server
  /// false = [imageUrl] is a generic bank card (no card name on it).
  final bool imageIsCardSpecific;
  final String? bankLogoUrl;
  final String? cardType; // "Super Premium Credit Card"
  final CardNetwork network;
  final String? variant; // card level variant (usually null)
  final List<CardOption> options; // only on search results
  final bool held; // search result: already in the user's wallet
  final CardSource source;
  final List<CardTag> tags; // perks shown on a friend's profile
  final String? applyUrl; // "Apply" on a friend's profile

  /// More than one network / tier to pick from.
  bool get canChangeNetwork => options.length > 1;

  /// "Visa Signature" (+ card variant when the API sends one).
  String get networkLabel =>
      [if (network.isKnown) network.display, ?variant].join(' ');

  /// True when [cardId] is this card or one of its options.
  bool hasId(String cardId) =>
      id == cardId || options.any((o) => o.id == cardId);

  factory CreditCard.fromJson(Map<String, dynamic> json) {
    // /me/cards wraps the card: { "card": {...}, "nickname", "addedAt" }
    final wrapped = json['card'];
    if (wrapped is Map) {
      return CreditCard.fromJson(wrapped.cast<String, dynamic>());
    }
    final issuer = (json['issuer'] as Map?)?.cast<String, dynamic>() ?? {};
    final options = ((json['options'] as List?) ?? const [])
        .whereType<Map>()
        .map((o) => CardOption.fromJson(o.cast<String, dynamic>()))
        .where((o) => o.id.isNotEmpty)
        .toList();
    final first = options.firstOrNull;
    return CreditCard(
      id: first?.id ?? json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      bank: JsonUtils.toStr(issuer['name']) ?? json['bank']?.toString() ?? '',
      bankLogoUrl: JsonUtils.toStr(issuer['logoUrl']),
      cardType: JsonUtils.toStr(json['cardType']),
      imageUrl: first?.imageUrl ?? JsonUtils.toStr(json['imageUrl']),
      imageIsCardSpecific:
          first?.imageIsCardSpecific ?? json['imageIsCardSpecific'] == true,
      design: CardDesign.fromJson(
        (json['design'] as Map?)?.cast<String, dynamic>(),
      ),
      network: first?.network ?? CardNetwork.fromJson(json['network']),
      variant: JsonUtils.toStr(json['variant']),
      options: options,
      held: json['held'] == true,
      source: CardSource.fromKey(json['source']),
      tags: ((json['tags'] as List?) ?? const [])
          .whereType<Map>()
          .map((t) => CardTag.fromJson(t.cast<String, dynamic>()))
          .where((t) => t.label.isNotEmpty)
          .toList(),
      applyUrl: JsonUtils.toStr(json['applyUrl']),
    );
  }

  /// Search result without the networks / variants the user already holds
  /// ("held": true). null when there is nothing left to add.
  CreditCard? withoutHeld() {
    if (held) return null;
    if (options.isEmpty) return this;
    final free = options.where((o) => !o.held).toList();
    if (free.isEmpty) return null;
    if (free.length == options.length) return this;
    return CreditCard(
      id: id,
      name: name,
      bank: bank,
      design: design,
      imageUrl: imageUrl,
      imageIsCardSpecific: imageIsCardSpecific,
      bankLogoUrl: bankLogoUrl,
      cardType: cardType,
      network: network,
      variant: variant,
      options: free,
      source: source,
      tags: tags,
      applyUrl: applyUrl,
    ).withOption(free.first);
  }

  /// Same card on another network / tier (picked in the network sheet).
  CreditCard withOption(CardOption option) => CreditCard(
    id: option.id,
    name: name,
    bank: bank,
    design: design,
    imageUrl: option.imageUrl ?? imageUrl,
    imageIsCardSpecific: option.imageUrl != null
        ? option.imageIsCardSpecific
        : imageIsCardSpecific,
    bankLogoUrl: bankLogoUrl,
    cardType: cardType,
    network: option.network,
    variant: variant,
    options: options,
    held: held,
    source: source,
    tags: tags,
    applyUrl: applyUrl,
  );

  CreditCard copyWith({CardSource? source, List<CardTag>? tags}) => CreditCard(
    id: id,
    name: name,
    bank: bank,
    design: design,
    imageUrl: imageUrl,
    imageIsCardSpecific: imageIsCardSpecific,
    bankLogoUrl: bankLogoUrl,
    cardType: cardType,
    network: network,
    variant: variant,
    options: options,
    held: held,
    source: source ?? this.source,
    tags: tags ?? this.tags,
    applyUrl: applyUrl,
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
