import 'package:flutter/material.dart' show Color;

import '../../../app/app_colors.dart' show AppColors;
import '../../../core/utils/json_utils.dart';
import '../../cards/models/credit_card.dart';

/// A store / app where the user pays a bill.
///
/// API: { "id": "swiggy", "name": "Swiggy", "category": "Dining",
///        "logoUrl": null, "logoText": "S", "color": "#FC6D1E" }
class Store {
  const Store({
    required this.id,
    required this.name,
    required this.category,
    required this.logoText,
    required this.color,
    this.logoUrl,
  });

  final String id;
  final String name;
  final String category; // "Dining"
  final String logoText; // "S", "my" (when there is no logoUrl)
  final Color color; // logo tile
  final String? logoUrl;

  factory Store.fromJson(Map<String, dynamic> json) {
    final name = json['name']?.toString() ?? '';
    return Store(
      id: json['id']?.toString() ?? name,
      name: name,
      category: json['category']?.toString() ?? '',
      logoText:
          JsonUtils.toStr(json['logoText']) ??
          (name.isEmpty ? '?' : name[0].toUpperCase()),
      color: JsonUtils.toColor(json['color'], AppColors.storeFallback),
      logoUrl: JsonUtils.toStr(json['logoUrl']),
    );
  }

  bool matches(String query) {
    final q = query.trim().toLowerCase();
    return q.isNotEmpty &&
        (name.toLowerCase().contains(q) || category.toLowerCase().contains(q));
  }
}

/// One row in "Best card for the bill": store + best card + % back.
///
/// API: { "store": Store, "card": CreditCard | null, "rate": 6.0,
///        "ownerName": "Divya Rao" | null }
class StoreMatch {
  const StoreMatch({
    required this.store,
    this.card,
    this.rate = 0,
    this.ownerName,
  });

  final Store store;
  final CreditCard? card; // null when no card in the circle earns anything
  final double rate; // % back
  final String? ownerName; // friend who holds the card (null = the user)

  factory StoreMatch.fromJson(Map<String, dynamic> json) {
    final card = (json['card'] as Map?)?.cast<String, dynamic>();
    return StoreMatch(
      store: Store.fromJson(
        (json['store'] as Map?)?.cast<String, dynamic>() ?? const {},
      ),
      card: card == null ? null : CreditCard.fromJson(card),
      rate: JsonUtils.toDouble(json['rate']),
      ownerName: JsonUtils.toStr(json['ownerName']),
    );
  }
}
