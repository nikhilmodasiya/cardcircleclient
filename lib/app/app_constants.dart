class AppConstants {
  static const String indiaDialCode = '+91';
  static const int mobileNumberLength = 10;
  static const int otpLength = 6;
  static const int usernameMinLength = 3;
  static const int usernameMaxLength = 30;
  static const String appVersion = '1.0.0';
  static const String termsVersion = '1';

  /// Wait this long after the last key press before checking the username.
  static const Duration usernameDebounce = Duration(milliseconds: 1500);
  static const String privacyVersion = '1';
}
