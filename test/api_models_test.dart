// Parses the JSON shapes the cards / circle / best card APIs are expected to
// return (see the comments on each model). Update when the backend confirms.
import 'package:cardcircleclient/features/cards/models/credit_card.dart';
import 'package:cardcircleclient/features/cards/models/gmail_import.dart';
import 'package:cardcircleclient/features/circle/models/circle_card.dart';
import 'package:cardcircleclient/features/circle/models/circle_person.dart';
import 'package:cardcircleclient/features/circle/models/follow.dart';
import 'package:cardcircleclient/features/circle/models/group.dart';
import 'package:cardcircleclient/features/circle/models/invite.dart';
import 'package:cardcircleclient/core/error/api_error.dart';
import 'package:cardcircleclient/features/home/models/journey.dart';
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

const _issuer = {
  'id': 9,
  'slug': 'hdfc-bank',
  'name': 'HDFC Bank',
  'logoUrl': 'https://x/hdfc-bank.svg',
};

const _searchItem = {
  'name': 'All Miles',
  'cardType': 'Premium Travel Credit Card',
  'issuer': _issuer,
  'imageUrl': 'https://x/hdfc.png',
  'options': [
    {
      'id': 606,
      'variant': null,
      'imageUrl': 'https://x/hdfc.png',
      'network': {
        'slug': 'mastercard',
        'name': 'Mastercard',
        'label': 'Mastercard',
        'variant': 'Standard',
      },
      'held': false,
    },
    {
      'id': 161,
      'variant': null,
      'imageUrl': 'https://x/hdfc.png',
      'network': {
        'slug': 'visa',
        'name': 'Visa',
        'label': 'Visa',
        'variant': 'Signature',
      },
      'held': false,
    },
  ],
  'held': false,
};

const _walletItem = {
  'card': {
    'id': 135,
    'name': 'Infinia-Metal',
    'cardType': 'Super Premium Credit Card',
    'variant': null,
    'imageUrl': 'https://x/infinia.png',
    'issuer': _issuer,
    'network': {
      'slug': 'visa',
      'name': 'Visa',
      'label': 'Visa',
      'variant': 'Infinite',
    },
    'status': 'active',
  },
  'nickname': null,
  'addedAt': '2026-11-30T14:56:53.993Z',
};

void main() {
  test('CreditCard.fromJson (old mock shape)', () {
    final card = CreditCard.fromJson(_card);
    expect(card.name, 'Millennia');
    expect(card.bank, 'HDFC Bank');
    expect(card.network.slug, 'mastercard');
    expect(card.variant, 'Gold');
    expect(card.source, CardSource.gmail);
    expect(card.design.pattern, CardPattern.waves);
    expect(card.design.colors.first, const Color(0xFF0B1D5C));
  });

  test('CreditCard.fromJson: GET /cards/search item', () {
    final card = CreditCard.fromJson(_searchItem);
    expect(card.id, '606'); // first option
    expect(card.name, 'All Miles');
    expect(card.bank, 'HDFC Bank');
    expect(card.cardType, 'Premium Travel Credit Card');
    expect(card.networkLabel, 'Mastercard Standard');
    expect(card.options.map((o) => o.id), ['606', '161']);
    expect(card.canChangeNetwork, isTrue);
    expect(card.hasId('161'), isTrue);

    final visa = card.withOption(card.options.last);
    expect(visa.id, '161');
    expect(visa.networkLabel, 'Visa Signature');
    expect(visa.name, 'All Miles');
  });

  test('CreditCard.withoutHeld hides held cards and variants', () {
    expect(
      CreditCard.fromJson({..._searchItem, 'held': true}).withoutHeld(),
      isNull,
    );

    final options = _searchItem['options']! as List;
    final firstHeld = CreditCard.fromJson({
      ..._searchItem,
      'options': [
        {...options.first as Map<String, dynamic>, 'held': true},
        options.last,
      ],
    }).withoutHeld()!;
    expect(firstHeld.options.map((o) => o.id), ['161']);
    expect(firstHeld.id, '161');

    expect(CreditCard.fromJson(_searchItem).withoutHeld()?.id, '606');
  });

  test('CreditCard.fromJson: GET /me/cards item', () {
    final card = CreditCard.fromJson(_walletItem);
    expect(card.id, '135');
    expect(card.name, 'Infinia-Metal');
    expect(card.bank, 'HDFC Bank');
    expect(card.networkLabel, 'Visa Infinite');
    expect(card.imageUrl, 'https://x/infinia.png');
    expect(card.canChangeNetwork, isFalse);
  });

  test('CreditCard.fromJson survives missing fields', () {
    final card = CreditCard.fromJson({'id': 'x'});
    expect(card.network.isKnown, isFalse);
    expect(card.networkLabel, '');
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

  test('ContactMatches.label uses the phonebook name', () {
    ContactMatch match(String? phone, Map<String, dynamic> user) =>
        ContactMatch.fromJson({'phone': phone, 'user': user});
    final matches = ContactMatches.label(
      const [
        PhoneContact(name: 'Rahul Office', phone: '+919876543210'),
        PhoneContact(name: 'Pooja Reddy', phone: '+919987023318'),
        PhoneContact(name: '', phone: '+919811120001'),
      ],
      [
        match('+919876543210', {
          'id': 'u1',
          'name': 'Rahul Kumar',
          'username': 'rahul_k',
          'followStatus': 'requested',
        }),
        // Deleted from the phone since the last sync -> CardCircle name.
        match('+919000000000', {
          'id': 'u2',
          'name': 'Aditya Bose',
          'username': 'adib',
        }),
        // No phone, no name -> username.
        match(null, {'id': 'u3', 'username': 'divya'}),
      ],
    );
    expect(matches.onApp.map((p) => p.name), [
      'Aditya Bose',
      'divya',
      'Rahul Office',
    ]);
    final rahul = matches.onApp.last;
    expect(rahul.subtitle, '@rahul_k');
    expect(rahul.followStatus, FollowStatus.requested);
    expect(matches.notOnApp.map((p) => p.name), [
      'Pooja Reddy',
      '+91 98111 20001',
    ]);
    expect(matches.notOnApp.first.isOnApp, isFalse);
  });

  test('FollowPage<FollowRequest>.fromJson', () {
    final page = FollowPage.fromJson({
      'data': [
        {
          'user': {
            'id': 'e06e',
            'username': 'jon',
            'name': 'Jon Snow',
            'photoUrl': null,
            'followStatus': 'none',
            'followedBy': 'requested',
          },
          'requestedAt': '2026-12-01T19:05:52.201Z',
        },
      ],
      'nextCursor': null,
    }, FollowRequest.fromJson);
    expect(page.hasMore, isFalse);
    final r = page.items.single;
    expect(r.user.id, 'e06e');
    expect(r.user.subtitle, '@jon');
    expect(r.requestedAt, DateTime.utc(2026, 12, 1, 19, 5, 52, 201));
  });

  test('Follower.fromJson + FollowStatus "accepted"', () {
    final f = Follower.fromJson({
      'user': {'id': 'u1', 'username': 'jon', 'followStatus': 'accepted'},
      'followedAt': '2026-12-01T19:14:29.216Z',
      'newCardPolicy': 'ask',
    });
    expect(f.user.followStatus, FollowStatus.following);
    expect(f.newCardPolicy, NewCardPolicy.ask);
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

  test('Journey.fromJson: GET /me/journey data', () {
    final journey = Journey.fromJson({
      'next': 'home',
      'onboarding': {'step': 'done', 'completedAt': '2026-12-01T10:04:00.000Z'},
      'setup': {
        'done': 1,
        'total': 2,
        'complete': false,
        'dismissed': false,
        'steps': [
          {
            'key': 'cards',
            'status': 'done',
            'count': 4,
            'at': '2026-12-01T10:06:12.000Z',
          },
          {'key': 'circle', 'status': 'pending', 'count': 0, 'at': null},
        ],
      },
      'features': [
        {'key': 'best_card', 'status': 'unexplored', 'at': null},
        {
          'key': 'gmail_import',
          'status': 'explored',
          'at': '2026-12-01T10:05:40.000Z',
        },
      ],
      'unexploredCount': 10,
    });
    expect(journey.next, 'home');
    expect(journey.onboarding.isDone, isTrue);
    expect(journey.setup.done, 1);
    expect(journey.setup.total, 2);
    expect(journey.setup.complete, isFalse);
    final cards = journey.setup.step(JourneyStep.cards)!;
    expect(cards.isDone, isTrue);
    expect(cards.count, 4);
    expect(cards.at, DateTime.utc(2026, 12, 1, 10, 6, 12));
    final circle = journey.setup.step(JourneyStep.circle)!;
    expect(circle.isDone, isFalse);
    expect(circle.at, isNull);
    expect(journey.features.map((f) => f.isExplored), [false, true]);
    expect(journey.unexploredCount, 10);
  });

  test('Journey.fromJson survives missing fields', () {
    final journey = Journey.fromJson({});
    expect(journey.setup.steps, isEmpty);
    expect(journey.setup.step(JourneyStep.cards), isNull);
    expect(journey.features, isEmpty);
  });

  test('JourneyMark.toJson: POST /me/journey/marks item', () {
    expect(const JourneyMark(JourneyFeature.news).toJson(), {
      'key': 'news',
      'state': 'seen',
    });
  });

  test('Follower shared cards + FollowPage total', () {
    final page = FollowPage.fromJson({
      'data': [
        {
          'user': {'id': 'u1', 'username': 'riya', 'cardCount': 4},
          'cards': [
            {'cardId': 158, 'shared': true},
            {'cardId': 159, 'shared': false},
          ],
        },
        {
          'user': {'id': 'u2', 'username': 'dev'},
          'sharedCardIds': [7, '8'],
        },
      ],
      'nextCursor': null,
      'total': 248,
    }, Follower.fromJson);
    expect(page.total, 248);
    expect(page.items[0].sharedCardIds, ['158']);
    expect(page.items[0].user.cardCount, 4);
    expect(page.items[1].sharedCardIds, ['7', '8']);
    expect(page.items[1].user.cardCount, isNull);
  });

  test('CircleCard.fromFriends groups by card, most held first', () {
    const a = CreditCard(id: 'a', name: 'Ace', bank: 'Axis Bank');
    const b = CreditCard(id: 'b', name: 'Magnus', bank: 'Axis Bank');
    const friends = [
      CircleFriend(id: 'f1', name: 'Riya', cards: [b]),
      CircleFriend(id: 'f2', name: 'Dev', cards: [a, b]),
    ];
    final cards = CircleCard.fromFriends(friends);
    expect(cards.map((c) => c.card.id), ['b', 'a']);
    expect(cards.first.holders.map((f) => f.id), ['f1', 'f2']);
    expect(cards.first.matches('riya'), isTrue);
    expect(
      CircleCard.isHeldIn(const [
        CreditCard(id: 'x', name: 'ace', bank: 'axis bank'),
      ], a),
      isTrue,
    );
  });

  test('CreditCard tags + applyUrl', () {
    final card = CreditCard.fromJson({
      'id': 158,
      'name': 'Ace',
      'bank': 'Axis Bank',
      'applyUrl': 'https://x/apply',
      'tags': [
        {'label': '5% utilities', 'tone': 'green'},
        {'label': 'Most used', 'tone': 'orange', 'icon': 'star'},
        {'label': ''},
      ],
    });
    expect(card.applyUrl, 'https://x/apply');
    expect(card.tags.map((t) => t.label), ['5% utilities', 'Most used']);
    expect(card.tags.last.tone, TagTone.orange);
    expect(card.tags.last.starred, isTrue);
  });

  test('Invite.fromJson: GET /me/invite data', () {
    final invite = Invite.fromJson({
      'code': 'YCMZQB4Q',
      'link': 'https://cardcircle.app/i/YCMZQB4Q',
      'message': 'Join me with my invite code YCMZQB4Q: https://cardcircle.app/i/YCMZQB4Q',
    });
    expect(invite.code, 'YCMZQB4Q');
    expect(invite.message, contains(invite.link));
  });

  test('CardAudienceMember: GET /me/cards/{id}/audience item', () {
    final m = CardAudienceMember.fromJson({
      'user': {'id': 'e06e', 'username': 'jon', 'name': 'Jon Snow'},
      'shared': true,
      'newCardPolicy': 'ask',
    });
    expect(m.user.id, 'e06e');
    expect(m.user.displayName, 'Jon Snow');
    expect(m.shared, isTrue);
  });

  test('FollowerSharing reads cards / cardIds', () {
    expect(
      FollowerSharing.fromJson({
        'cards': [
          {'cardId': 158, 'shared': true},
          {'cardId': 159, 'shared': false},
        ],
        'newCardPolicy': 'ask',
      }).cardIds,
      ['158'],
    );
    expect(
      FollowerSharing.fromJson({
        'cardIds': [1, 2],
      }).cardIds,
      ['1', '2'],
    );
  });

  test('BlockedUser reads wrapped or bare user', () {
    expect(
      BlockedUser.fromJson({
        'user': {'id': 'a', 'username': 'x'},
      }).user.id,
      'a',
    );
    expect(BlockedUser.fromJson({'id': 'b', 'username': 'y'}).user.id, 'b');
  });

  test('Groups: list item + detail', () {
    final g = CircleGroup.fromJson({
      'id': 'g1',
      'name': 'Family',
      'memberCount': 2,
      'createdAt': '2026-12-01T10:00:00.000Z',
    });
    expect(g.memberCount, 2);
    expect(g.createdAt, isNotNull);
    final d = GroupDetail.fromJson({
      'id': 'g1',
      'name': 'Family',
      'members': [
        {
          'user': {'id': 'u1', 'followStatus': 'accepted'},
          'addedAt': 'string',
          'sharedCardCount': 3,
        },
      ],
    });
    expect(d.group.memberCount, 1);
    expect(d.members.single.sharedCardCount, 3);
    expect(d.members.single.user.followStatus, FollowStatus.following);
  });

  test('ApiError NOT_FOLLOWING carries userIds', () {
    final e = ApiError.fromJson({
      'success': false,
      'message': 'Groups can only have people you follow',
      'code': 'NOT_FOLLOWING',
      'data': {
        'userIds': ['e06e'],
        'requestId': 'r',
      },
    });
    expect(e.code, ApiError.notFollowing);
    expect(e.userIds, ['e06e']);
  });
}
