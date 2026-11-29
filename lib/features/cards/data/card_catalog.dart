import 'package:flutter/material.dart' show Color;

import '../models/credit_card.dart';

/// Mock list of cards the user can search and add.
/// TODO: replace with the cards search API when it is ready.
class CardCatalog {
  static const millennia = CreditCard(
    id: 'hdfc-millennia',
    name: 'Millennia',
    bank: 'HDFC Bank',
    design: CardDesign(
      colors: [Color(0xFF0B1D5C), Color(0xFF2C4FD8)],
      pattern: CardPattern.waves,
      accent: Color(0x557FA8FF),
    ),
  );

  static const ace = CreditCard(
    id: 'axis-ace',
    name: 'Ace',
    bank: 'Axis Bank',
    design: CardDesign(
      colors: [Color(0xFF0E1211), Color(0xFF1C2421)],
      pattern: CardPattern.arc,
      accent: Color(0xFFB7F34A),
    ),
  );

  static const amazonPay = CreditCard(
    id: 'icici-amazon-pay',
    name: 'Amazon Pay',
    bank: 'ICICI Bank',
    design: CardDesign(
      colors: [Color(0xFF0F141C), Color(0xFF26303D)],
      pattern: CardPattern.lines,
      accent: Color(0x3389B4FF),
    ),
  );

  static const magnus = CreditCard(
    id: 'axis-magnus',
    name: 'Magnus',
    bank: 'Axis Bank',
    design: CardDesign(
      colors: [Color(0xFF2A0A12), Color(0xFF5A1426)],
      pattern: CardPattern.stripes,
      accent: Color(0x22FFFFFF),
    ),
  );

  static const regalia = CreditCard(
    id: 'hdfc-regalia',
    name: 'Regalia Gold',
    bank: 'HDFC Bank',
    design: CardDesign(
      colors: [Color(0xFFB08A3E), Color(0xFFE2C77D)],
      pattern: CardPattern.lines,
      accent: Color(0x33FFFFFF),
    ),
  );

  static const infinia = CreditCard(
    id: 'hdfc-infinia',
    name: 'Infinia',
    bank: 'HDFC Bank',
    design: CardDesign(
      colors: [Color(0xFF050608), Color(0xFF22252B)],
      pattern: CardPattern.lines,
      accent: Color(0x22FFFFFF),
    ),
  );

  static const sbiCashback = CreditCard(
    id: 'sbi-cashback',
    name: 'Cashback',
    bank: 'SBI Card',
    design: CardDesign(
      colors: [Color(0xFF0A2A4A), Color(0xFF1E6FA8)],
      pattern: CardPattern.waves,
      accent: Color(0x4400E0FF),
    ),
  );

  static const swiggyHdfc = CreditCard(
    id: 'hdfc-swiggy',
    name: 'Swiggy',
    bank: 'HDFC Bank',
    design: CardDesign(
      colors: [Color(0xFFE85D0C), Color(0xFFFF8A3D)],
      pattern: CardPattern.arc,
      accent: Color(0x66FFFFFF),
    ),
  );

  static const atlas = CreditCard(
    id: 'axis-atlas',
    name: 'Atlas',
    bank: 'Axis Bank',
    design: CardDesign(
      colors: [Color(0xFF14202B), Color(0xFF34495C)],
      pattern: CardPattern.lines,
      accent: Color(0x33D4E5F5),
    ),
  );

  static const all = [
    millennia,
    ace,
    amazonPay,
    magnus,
    regalia,
    infinia,
    sbiCashback,
    swiggyHdfc,
    atlas,
  ];

  static CreditCard? byId(String id) {
    for (final card in all) {
      if (card.id == id) return card;
    }
    return null;
  }

  static List<CreditCard> search(String query) =>
      all.where((c) => c.matches(query)).toList();

  /// Cards a Gmail scan "finds", in the order they show up.
  /// TODO: replace with the Gmail import API.
  static const gmailFound = [millennia, ace, amazonPay, magnus];
}
