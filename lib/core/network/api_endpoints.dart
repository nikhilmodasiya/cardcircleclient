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
}
