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
  static const String journey = '/me/journey'; // GET Home setup steps
  static const String journeyMarks = '/me/journey/marks'; // POST

  // Contacts (phone numbers only, never names)
  static const String contacts = '/me/contacts'; // DELETE all synced numbers
  static const String contactsSync = '/me/contacts/sync'; // POST full / delta
  static const String contactsMatches = '/me/contacts/matches'; // GET

  // Follow
  static String follow(String userId) => '/users/$userId/follow'; // POST/DEL
  static const String followRequests = '/me/follow-requests'; // GET
  static String acceptFollowRequest(String userId) =>
      '/me/follow-requests/$userId/accept'; // POST
  static String declineFollowRequest(String userId) =>
      '/me/follow-requests/$userId/decline'; // POST
  static const String followers = '/me/followers'; // GET ?limit=&cursor=
  // TODO: confirm with the backend.
  static String followerCards(String userId) =>
      '/me/followers/$userId/cards'; // PUT { cardIds, newCardPolicy }
  static const String following = '/me/following'; // GET ?limit=&cursor=

  // Cards
  static const String myCards = '/me/cards'; // GET list, POST add
  static String myCard(String id) => '/me/cards/$id'; // DELETE remove
  static const String cardSearch = '/cards/search'; // GET ?q=&limit=

  // TODO: confirm the paths below with the backend when the APIs are ready.

  // Gmail import
  static const String gmailConnect = '/cards/gmail/connect'; // POST
  static const String gmailImport = '/cards/gmail/import'; // GET progress
  static const String gmailNotify = '/cards/gmail/notify'; // POST
  static const String gmail = '/cards/gmail'; // DELETE disconnect

  // Circle
  static const String usersSearch = '/users/search'; // GET ?q=
  static const String circleSummary = '/circle/summary'; // GET
  static const String circleSetupDone = '/circle/setup-complete'; // POST
  static const String inviteLink = '/invites/link'; // GET

  // Best card for the bill
  static const String bestCard = '/bill/best-card'; // GET ?q=
}
