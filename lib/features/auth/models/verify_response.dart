import 'auth_tokens.dart';

/// POST /auth/verify  ->  data: { accessToken, refreshToken, account: { id, isNew } }
class VerifyResponse {
  const VerifyResponse({
    required this.message,
    required this.tokens,
    required this.accountId,
    required this.isNew,
  });

  final String message;
  final AuthTokens tokens;
  final String accountId;
  final bool isNew; // true -> create profile, false -> dashboard

  factory VerifyResponse.fromJson(Map<String, dynamic> json) {
    final data = (json['data'] as Map?)?.cast<String, dynamic>() ?? {};
    final account = (data['account'] as Map?)?.cast<String, dynamic>() ?? {};
    return VerifyResponse(
      message: json['message']?.toString() ?? '',
      tokens: AuthTokens.fromJson(data),
      accountId: account['id']?.toString() ?? '',
      isNew: account['isNew'] == true,
    );
  }
}
