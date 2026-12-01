import 'package:cardcircleclient/core/utils/phone_utils.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('PhoneUtils.normalize: address-book formats -> E.164', () {
    expect(PhoneUtils.normalize('+91 98111 20001'), '+919811120001');
    expect(PhoneUtils.normalize('098111-20001'), '+919811120001');
    expect(PhoneUtils.normalize('(981) 112 0001'), '+919811120001');
    expect(PhoneUtils.normalize('919811120001'), '+919811120001');
    expect(PhoneUtils.normalize('0044 7700 900123'), '+447700900123');
    expect(PhoneUtils.normalize('+1 415 555 0100'), '+14155550100');
  });

  test('PhoneUtils.normalize: rejects short codes and junk', () {
    expect(PhoneUtils.normalize('*121#'), isNull);
    expect(PhoneUtils.normalize('121'), isNull);
    expect(PhoneUtils.normalize(''), isNull);
    expect(PhoneUtils.normalize('+12'), isNull);
  });

  test('PhoneUtils.format', () {
    expect(PhoneUtils.format('+919811120001'), '+91 98111 20001');
    expect(PhoneUtils.format('+14155550100'), '+14155550100');
  });
}
