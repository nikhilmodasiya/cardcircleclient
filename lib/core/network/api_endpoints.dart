/// All API paths in one place. Base URL lives in dio_provider.dart.
class ApiEndpoints {
  static const String sendOtp = '/auth/otp';
  static const String resendOtp = '/auth/otp/resend';
  static const String verifyOtp = '/auth/verify';
  static const String refresh = '/auth/refresh';
  static const String logout = '/auth/logout';
  static const String deleteAccount = '/auth/delete-account';
  static const String me = '/me';
  static const String mePhoto = '/me/photo';
  static const String usernameAvailable = '/users/username-available';
  static const String config = '/config';

  // TODO: confirm the paths below with the backend when the APIs are ready.

  // Cards
  static const String myCards = '/cards/me'; // GET list, PUT save list
  static const String cardCatalog = '/cards/catalog'; // GET ?q=
  static const String gmailConnect = '/cards/gmail/connect'; // POST
  static const String gmailImport = '/cards/gmail/import'; // GET progress
  static const String gmailNotify = '/cards/gmail/notify'; // POST
  static const String gmail = '/cards/gmail'; // DELETE disconnect

  // Circle
  static const String contactsMatch = '/contacts/match'; // POST
  static const String usersSearch = '/users/search'; // GET ?q=
  static const String followRequests = '/follow-requests'; // POST / DELETE
  static const String circleSummary = '/circle/summary'; // GET
  static const String circleSetupDone = '/circle/setup-complete'; // POST
  static const String inviteLink = '/invites/link'; // GET

  // Best card for the bill
  static const String bestCard = '/bill/best-card'; // GET ?q=
}
