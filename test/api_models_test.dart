// Parses the JSON shapes the cards / circle / best card APIs are expected to
// return (see the comments on each model). Update when the backend confirms.
import 'package:cardcircleclient/features/cards/models/credit_card.dart';
import 'package:cardcircleclient/features/cards/models/gmail_import.dart';
import 'package:cardcircleclient/features/circle/models/circle_person.dart';
import 'package:cardcircleclient/features/home/models/store.dart';
import 'package:flutter/material.dart' show Color;
import 'package:flutter_test/flutter_test.dart';

const _card = {
  'id': 'hdfc-millennia',
  'name': 'Millennia',
  'bank': 'HDFC Bank',
  'design': {
    'colors': ['#0B1D5C', '#2C4FD8'],
    'pattern': 'waves',
  },
  'network': 'mastercard',
  'variant': 'Gold',
  'variants': ['Classic', 'Gold'],
  'source': 'gmail',
};

void main() {
  test('CreditCard.fromJson / toSaveJson', () {
    final card = CreditCard.fromJson(_card);
    expect(card.name, 'Millennia');
    expect(card.network, CardNetwork.mastercard);
    expect(card.variant, 'Gold');
    expect(card.variants, ['Classic', 'Gold']);
    expect(card.source, CardSource.gmail);
    expect(card.design.pattern, CardPattern.waves);
    expect(card.design.colors.first, const Color(0xFF0B1D5C));
    expect(card.toSaveJson(), {
      'cardId': 'hdfc-millennia',
      'network': 'mastercard',
      'variant': 'Gold',
      'source': 'gmail',
    });
  });

  test('CreditCard.fromJson survives missing fields', () {
    final card = CreditCard.fromJson({'id': 'x'});
    expect(card.network, CardNetwork.visa);
    expect(card.variant, 'Classic');
    expect(card.design.colors, CardDesign.fallback.colors);
  });

  test('GmailImport.fromJson: percent -> 0..1, cards marked gmail', () {
    final import = GmailImport.fromJson({
      'status': 'scanning',
      'progress': 29,
      'cards': [
        {..._card, 'source': 'manual'},
      ],
    });
    expect(import.status, GmailStatus.scanning);
    expect(import.progress, closeTo(0.29, 0.001));
    expect(import.cards.single.source, CardSource.gmail);
  });

  test('CircleSummary.fromJson', () {
    final summary = CircleSummary.fromJson({
      'isSetUp': true,
      'friends': [
        {
          'id': 'f1',
          'name': 'Rahul Kumar',
          'cards': [_card],
        },
      ],
      'pendingRequests': 5,
      'incomingRequests': 2,
    });
    expect(summary.isSetUp, isTrue);
    expect(summary.friends.single.initials, 'RK');
    expect(summary.friends.single.cards.single.name, 'Millennia');
    expect(summary.pendingRequests, 5);
    expect(summary.incomingRequests, 2);
  });

  test('ContactMatches.fromJson', () {
    final matches = ContactMatches.fromJson({
      'onApp': [
        {
          'id': 'u1',
          'name': 'Aditya Bose',
          'username': 'adib',
          'followStatus': 'requested',
        },
      ],
      'notOnApp': [
        {'name': 'Pooja Reddy', 'phone': '+91 99870 23318'},
      ],
    });
    expect(matches.onApp.single.isOnApp, isTrue);
    expect(matches.onApp.single.followStatus, FollowStatus.requested);
    expect(matches.notOnApp.single.isOnApp, isFalse);
    expect(matches.notOnApp.single.subtitle, '+91 99870 23318');
  });

  test('StoreMatch.fromJson', () {
    final match = StoreMatch.fromJson({
      'store': {'id': 'swiggy', 'name': 'Swiggy', 'category': 'Dining'},
      'card': _card,
      'rate': 6,
      'ownerName': 'Divya Rao',
    });
    expect(match.store.logoText, 'S');
    expect(match.card?.name, 'Millennia');
    expect(match.rate, 6.0);
    expect(match.ownerName, 'Divya Rao');
  });
}
