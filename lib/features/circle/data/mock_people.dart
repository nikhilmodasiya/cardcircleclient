import '../../../app/app_colors.dart' show AppPalette;
import '../../cards/data/card_catalog.dart';
import '../../cards/models/credit_card.dart';
import '../models/circle_person.dart';

/// Mock data for [MockCircleRepo] / [ContactsService] until the
/// contacts, users search and circle APIs exist.
class MockPeople {
  static const _pink = AppPalette.pink;
  static const _cyan = AppPalette.cyan;
  static const _salmon = AppPalette.salmon;
  static const _amber = AppPalette.amber;
  static const _lime = AppPalette.lime;

  /// Contacts that are on CardCircle.
  static const onApp = [
    CirclePerson(id: 'u1', name: 'Aditya Bose', username: 'adib', color: _pink),
    CirclePerson(
      id: 'u2',
      name: 'Sneha Pillai',
      username: 'snehap',
      color: _cyan,
    ),
    CirclePerson(
      id: 'u3',
      name: 'Rohan Gupta',
      username: 'rohang',
      color: _salmon,
    ),
    CirclePerson(
      id: 'u4',
      name: 'Priya Desai',
      username: 'priyad',
      color: _pink,
    ),
    CirclePerson(
      id: 'u5',
      name: 'Vikram Sethi',
      username: 'vikrams',
      color: _cyan,
    ),
  ];

  /// Other app users, found only by searching.
  static const directory = [
    CirclePerson(
      id: 'u6',
      name: 'Tara Menon',
      username: 'taram',
      color: _salmon,
    ),
    CirclePerson(
      id: 'u7',
      name: 'Kabir Shah',
      username: 'kabirs',
      color: _amber,
    ),
    CirclePerson(id: 'u8', name: 'Neha Singh', username: 'nehas', color: _cyan),
  ];

  /// Friends who approved the user's request (Home "Your circle").
  static final friends = [
    CircleFriend(
      id: 'f1',
      name: 'Rahul Kumar',
      username: 'rahulk',
      color: _salmon,
      cards: [
        CardCatalog.ace.copyWith(
          tags: const [
            CardTag('5% utilities'),
            CardTag('Most used', tone: TagTone.orange, starred: true),
          ],
        ),
        CardCatalog.sbiCashback.copyWith(
          tags: const [CardTag('5% online', tone: TagTone.purple)],
        ),
      ],
    ),
    CircleFriend(
      id: 'f2',
      name: 'Divya Rao',
      username: 'divyar',
      color: _pink,
      cards: [
        CardCatalog.magnus.copyWith(
          tags: const [CardTag('Lounge access', tone: TagTone.blue)],
        ),
        CardCatalog.swiggyHdfc.copyWith(
          tags: const [CardTag('10% Swiggy', tone: TagTone.orange)],
        ),
      ],
    ),
    CircleFriend(
      id: 'f3',
      name: 'Arjun Iyer',
      username: 'arjuni',
      color: _lime,
      cards: [
        CardCatalog.regalia.copyWith(
          tags: const [CardTag('4 pts / Rs 150', tone: TagTone.blue)],
        ),
      ],
    ),
    CircleFriend(
      id: 'f4',
      name: 'Nikhil Shetty',
      username: 'nikhils',
      color: AppPalette.sky,
      cards: [
        CardCatalog.infinia,
        CardCatalog.amazonPay.copyWith(
          tags: const [CardTag('5% Amazon', tone: TagTone.orange)],
        ),
      ],
    ),
    CircleFriend(
      id: 'f5',
      name: 'Tanya Mehra',
      username: 'tanyam',
      color: _salmon,
      cards: [CardCatalog.atlas],
    ),
  ];

  static const inviteLink = 'https://cardcircle.app/invite';
}
