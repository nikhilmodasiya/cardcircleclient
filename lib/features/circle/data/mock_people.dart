import '../../../app/app_colors.dart' show AppPalette;
import '../../cards/data/card_catalog.dart';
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
  static const friends = [
    CircleFriend(
      id: 'f1',
      name: 'Rahul Kumar',
      color: _salmon,
      cards: [CardCatalog.ace, CardCatalog.sbiCashback],
    ),
    CircleFriend(
      id: 'f2',
      name: 'Divya Rao',
      color: _pink,
      cards: [CardCatalog.magnus, CardCatalog.swiggyHdfc],
    ),
    CircleFriend(
      id: 'f3',
      name: 'Arjun Iyer',
      color: _lime,
      cards: [CardCatalog.regalia],
    ),
    CircleFriend(
      id: 'f4',
      name: 'Nikhil Shetty',
      color: AppPalette.sky,
      cards: [CardCatalog.infinia, CardCatalog.amazonPay],
    ),
    CircleFriend(
      id: 'f5',
      name: 'Tanya Mehra',
      color: _salmon,
      cards: [CardCatalog.atlas],
    ),
  ];

  /// People who asked to follow the user.
  static const incomingRequests = 2;

  static const inviteLink = 'https://cardcircle.app/invite';
}
