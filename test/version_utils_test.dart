import 'package:cardcircleclient/core/utils/version_utils.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('older / newer / equal', () {
    expect(VersionUtils.isOlder('1.0.0+1', '1.0.1+1'), isTrue);
    expect(VersionUtils.isOlder('1.0.1+1', '1.0.1+2'), isTrue);
    expect(VersionUtils.isOlder('1.0.1+1', '1.0.1+1'), isFalse);
    expect(VersionUtils.isOlder('1.0.2+1', '1.0.1+9'), isFalse);
    expect(VersionUtils.isOlder('1.10.0', '1.9.9'), isFalse);
    expect(VersionUtils.compare('1.2', '1.2.0+0'), 0);
    expect(VersionUtils.isOlder('1.2+5', '1.2.1'), isTrue);
  });
}
