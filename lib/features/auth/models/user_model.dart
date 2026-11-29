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
    );
  }
}
