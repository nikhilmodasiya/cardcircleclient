/// GET /me and PUT /me  ->  data: { id, username, name, email, dob, ... }
class UserModel {
  const UserModel({
    required this.message,
    required this.id,
    this.username,
    this.name,
    this.email,
    this.emailVerified = false,
    this.dob,
    this.photoUrl,
    this.phoneLast4,
    this.onboardingStep,
    this.followingCount = 0,
    this.followersCount = 0,
    this.followRequestsCount = 0,
  });

  final String message;
  final String id;
  final String? username;
  final String? name;
  final String? email;
  final bool emailVerified;
  final String? dob; // "2000-12-07"
  final String? photoUrl;
  final String? phoneLast4;
  final String? onboardingStep;

  // Profile screen stats. TODO: confirm the key names with the backend.
  final int followingCount;
  final int followersCount;
  final int followRequestsCount; // pending requests -> "2 requests"

  /// "Aarav Mehta" -> "AM", "?" when there is no name.
  String get initials {
    final parts = (name ?? '').trim().split(RegExp(r'\s+'));
    final letters = parts.where((p) => p.isNotEmpty).take(2).map((p) => p[0]);
    return letters.isEmpty ? '?' : letters.join().toUpperCase();
  }

  /// Used on app restart to decide: create profile or dashboard.
  bool get isProfileComplete =>
      (username ?? '').isNotEmpty && (name ?? '').isNotEmpty;

  factory UserModel.fromJson(Map<String, dynamic> json) {
    final data = (json['data'] as Map?)?.cast<String, dynamic>() ?? {};
    final phone = (data['phone'] as Map?)?.cast<String, dynamic>() ?? {};
    final onboarding =
        (data['onboarding'] as Map?)?.cast<String, dynamic>() ?? {};
    return UserModel(
      message: json['message']?.toString() ?? '',
      id: data['id']?.toString() ?? '',
      username: data['username']?.toString(),
      name: data['name']?.toString(),
      email: data['email']?.toString(),
      emailVerified: data['emailVerified'] == true,
      dob: data['dob']?.toString(),
      photoUrl: data['photoUrl']?.toString(),
      phoneLast4: phone['last4']?.toString(),
      onboardingStep: onboarding['step']?.toString(),
      followingCount: _int(data['followingCount']),
      followersCount: _int(data['followersCount']),
      followRequestsCount: _int(data['followRequestsCount']),
    );
  }

  static int _int(Object? v) => v is num ? v.toInt() : int.tryParse('$v') ?? 0;
}
