/// POST /auth/otp  ->  data: { challengeId, expiresIn, resendAfter }
class OtpChallenge {
  const OtpChallenge({
    required this.message,
    required this.challengeId,
    required this.expiresIn,
    required this.resendAfter,
  });

  final String message;
  final String challengeId;
  final int expiresIn; // seconds
  final int resendAfter; // seconds

  factory OtpChallenge.fromJson(Map<String, dynamic> json) {
    final data = (json['data'] as Map?)?.cast<String, dynamic>() ?? {};
    return OtpChallenge(
      message: json['message']?.toString() ?? '',
      challengeId: data['challengeId']?.toString() ?? '',
      expiresIn: (data['expiresIn'] as num?)?.toInt() ?? 300,
      resendAfter: (data['resendAfter'] as num?)?.toInt() ?? 30,
    );
  }
}
