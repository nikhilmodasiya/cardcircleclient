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

  /// true = use mock data (no API yet). Flip each one to false when its
  /// backend API is ready; nothing else in the app needs to change.
  static const bool mockCardsApi = false; // my cards, search, add, remove
  static const bool mockGmailApi = true; // Gmail import
  static const bool mockCircleApi = true; // contacts, follow, circle summary
  static const bool mockBestCardApi = true; // "Best card for the bill"

  /// Fake network delay for the mock repos, so loaders show like real calls.
  static const Duration mockDelay = Duration(milliseconds: 400);

  /// Max results for the card search API.
  static const int cardSearchLimit = 20;

  /// Wait this long after the last key press before searching.
  static const Duration searchDebounce = Duration(milliseconds: 300);

  /// Wait this long after the last key press before searching cards
  /// (Add your cards screen).
  static const Duration cardSearchDebounce = Duration(milliseconds: 3000);

  /// How often to ask the server for Gmail import progress.
  static const Duration gmailPollInterval = Duration(milliseconds: 1500);
}
