import '../../app/app_constants.dart' show AppConstants;

/// Phone numbers as they come out of the address book.
class PhoneUtils {
  /// Any saved format -> E.164 ("+919811120001"). null when it can't be a
  /// real mobile number (short codes, "*121#", empty, ...).
  ///   "+91 98111 20001" / "098111 20001" / "98111-20001" -> "+919811120001"
  ///   "0044 7700 900123" -> "+447700900123"
  static String? normalize(String raw) {
    final trimmed = raw.trim();
    var digits = trimmed.replaceAll(RegExp(r'\D'), '');
    if (trimmed.startsWith('+')) return _valid('+$digits');
    if (digits.startsWith('00')) return _valid('+${digits.substring(2)}');

    final local = AppConstants.mobileNumberLength;
    final country = AppConstants.indiaDialCode.substring(1); // "91"
    if (digits.length == local + 1 && digits.startsWith('0')) {
      digits = digits.substring(1); // trunk prefix "0"
    }
    if (digits.length == local) return '+$country$digits';
    if (digits.length == local + country.length && digits.startsWith(country)) {
      return '+$digits';
    }
    return null;
  }

  /// E.164 -> how it is shown in lists. Indian numbers: "+91 98111 20001";
  /// others are left as they are.
  static String format(String e164) {
    final code = AppConstants.indiaDialCode;
    final rest = e164.startsWith(code) ? e164.substring(code.length) : null;
    if (rest == null || rest.length != AppConstants.mobileNumberLength) {
      return e164;
    }
    return '$code ${rest.substring(0, 5)} ${rest.substring(5)}';
  }

  // E.164: "+" then 8..15 digits.
  static String? _valid(String e164) =>
      RegExp(r'^\+\d{8,15}$').hasMatch(e164) ? e164 : null;
}
