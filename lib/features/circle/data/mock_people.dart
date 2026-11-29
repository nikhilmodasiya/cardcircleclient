import 'package:flutter/material.dart' show Color;

import '../../cards/data/card_catalog.dart';
import '../models/circle_person.dart';

/// Mock data for [MockCircleRepo] / [ContactsService] until the
/// contacts, users search and circle APIs exist.
class MockPeople {
  static const _pink = Color(0xFFF2508B);
  static const _cyan = Color(0xFF2CC8E0);
  static const _salmon = Color(0xFFF7A07A);
  static const _amber = Color(0xFFFBBF24);
  static const _lime = Color(0xFFB8E831);

  /// What the phone's address book "returns".
  static const phoneContacts = [
    PhoneContact(name: 'Aditya Bose', phone: '+91 98111 20001'),
    PhoneContact(name: 'Sneha Pillai', phone: '+91 98111 20002'),
    PhoneContact(name: 'Rohan Gupta', phone: '+91 98111 20003'),
    PhoneContact(name: 'Priya Desai', phone: '+91 98111 20004'),
    PhoneContact(name: 'Vikram Sethi', phone: '+91 98111 20005'),
    PhoneContact(name: 'Ishaan Malhotra', phone: '+91 98200 41172'),
    PhoneContact(name: 'Pooja Reddy', phone: '+91 99870 23318'),
    PhoneContact(name: 'Manav Khanna', phone: '+91 90040 77651'),
  ];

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

  /// Contacts not on CardCircle yet.
  static const notOnApp = [
    CirclePerson(
      id: 'c1',
      name: 'Ishaan Malhotra',
      phone: '+91 98200 41172',
      color: _pink,
    ),
    CirclePerson(
      id: 'c2',
      name: 'Pooja Reddy',
      phone: '+91 99870 23318',
      color: _amber,
    ),
    CirclePerson(
      id: 'c3',
      name: 'Manav Khanna',
      phone: '+91 90040 77651',
      color: _lime,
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
      color: Color(0xFF93C5FD),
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
