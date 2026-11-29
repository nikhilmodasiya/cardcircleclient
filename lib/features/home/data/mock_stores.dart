import 'package:flutter/material.dart' show Color;

import '../../cards/data/card_catalog.dart';
import '../models/store.dart';

/// A store + reward rates per card, for [MockBestCardRepo] only.
/// With the real API the server works out the best card.
class MockStore {
  const MockStore(this.store, this.rates, {this.isPopular = false});

  final Store store;
  final Map<String, double> rates; // card id -> % back
  final bool isPopular; // shown before the user searches

  static const double baseRate = 1.0; // any card not listed in [rates]

  double rateFor(String cardId) => rates[cardId] ?? baseRate;
}

class MockStores {
  static final all = [
    MockStore(
      const Store(
        id: 'swiggy',
        name: 'Swiggy',
        category: 'Dining',
        logoText: 'S',
        color: Color(0xFFFC6D1E),
      ),
      {
        CardCatalog.swiggyHdfc.id: 10,
        CardCatalog.sbiCashback.id: 5,
        CardCatalog.millennia.id: 5,
        CardCatalog.ace.id: 4,
        CardCatalog.magnus.id: 1.2,
      },
      isPopular: true,
    ),
    MockStore(
      const Store(
        id: 'amazon',
        name: 'Amazon',
        category: 'Shopping',
        logoText: 'a',
        color: Color(0xFF1F2733),
      ),
      {
        CardCatalog.amazonPay.id: 5,
        CardCatalog.sbiCashback.id: 5,
        CardCatalog.millennia.id: 5,
        CardCatalog.magnus.id: 1.2,
      },
      isPopular: true,
    ),
    MockStore(
      const Store(
        id: 'makemytrip',
        name: 'MakeMyTrip',
        category: 'Travel',
        logoText: 'my',
        color: Color(0xFFE0102C),
      ),
      {
        CardCatalog.magnus.id: 6,
        CardCatalog.atlas.id: 5,
        CardCatalog.infinia.id: 5,
        CardCatalog.regalia.id: 3.3,
      },
      isPopular: true,
    ),
    MockStore(
      const Store(
        id: 'airtel',
        name: 'Airtel',
        category: 'Bills',
        logoText: 'a',
        color: Color(0xFFE40000),
      ),
      {
        CardCatalog.ace.id: 5,
        CardCatalog.amazonPay.id: 2,
        CardCatalog.magnus.id: 1.2,
      },
      isPopular: true,
    ),
    MockStore(
      const Store(
        id: 'zomato',
        name: 'Zomato',
        category: 'Dining',
        logoText: 'z',
        color: Color(0xFFE23744),
      ),
      {
        CardCatalog.ace.id: 4,
        CardCatalog.millennia.id: 5,
        CardCatalog.sbiCashback.id: 5,
      },
    ),
    MockStore(
      const Store(
        id: 'myntra',
        name: 'Myntra',
        category: 'Shopping',
        logoText: 'M',
        color: Color(0xFFFF3F6C),
      ),
      {CardCatalog.millennia.id: 5, CardCatalog.sbiCashback.id: 5},
    ),
    MockStore(
      const Store(
        id: 'uber',
        name: 'Uber',
        category: 'Travel',
        logoText: 'U',
        color: Color(0xFF000000),
      ),
      {CardCatalog.ace.id: 4, CardCatalog.millennia.id: 5},
    ),
    MockStore(
      const Store(
        id: 'bigbasket',
        name: 'BigBasket',
        category: 'Groceries',
        logoText: 'bb',
        color: Color(0xFF84C225),
      ),
      {CardCatalog.ace.id: 1.5, CardCatalog.sbiCashback.id: 5},
    ),
  ];
}
