import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Asks the user for read-only Gmail access and returns a Google
/// server auth code for the backend (POST /cards/gmail/connect).
/// Returns null when the user cancels.
///
/// TODO: when the backend is ready:
///   1. add `google_sign_in` to pubspec.yaml
///   2. set up the OAuth client ids (Android SHA-1, iOS URL scheme)
///   3. request the scope 'https://www.googleapis.com/auth/gmail.readonly'
///      with the backend's serverClientId and return the serverAuthCode.
class GmailAuthService {
  Future<String?> requestAccess() async => 'mock-auth-code';
}

final gmailAuthServiceProvider = Provider<GmailAuthService>(
  (ref) => GmailAuthService(),
);
