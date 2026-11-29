import 'dart:io' show Platform;

/// GET /config -> data: { android_version, ios_version, playstore, appstore,
/// terms_condition_url, terms_condition_version, policy_url, policy_version,
/// is_force_update, ... }
class AppConfig {
  const AppConfig({
    required this.androidVersion,
    required this.iosVersion,
    required this.playStoreUrl,
    required this.appStoreUrl,
    required this.termsUrl,
    required this.termsVersion,
    required this.policyUrl,
    required this.policyVersion,
    required this.isForceUpdate,
    this.phone,
    this.telephone,
    this.email,
    this.website,
    this.aboutUs,
    this.contactPreferences,
  });

  final String androidVersion; // latest store version, e.g. "1.0.1+1"
  final String iosVersion;
  final String playStoreUrl;
  final String appStoreUrl;
  final String termsUrl;
  final String termsVersion; // sent as consent in /auth/verify
  final String policyUrl;
  final String policyVersion; // sent as consent in /auth/verify
  final bool isForceUpdate;
  final String? phone;
  final String? telephone;
  final String? email;
  final String? website;
  final String? aboutUs;
  final String? contactPreferences;

  /// Latest version for the platform the app is running on.
  String get latestVersion => Platform.isIOS ? iosVersion : androidVersion;
  String get storeUrl => Platform.isIOS ? appStoreUrl : playStoreUrl;

  factory AppConfig.fromJson(Map<String, dynamic> json) {
    final data = (json['data'] as Map?)?.cast<String, dynamic>() ?? {};
    String s(String key) => data[key]?.toString() ?? '';
    String? opt(String key) => data[key]?.toString();
    return AppConfig(
      androidVersion: s('android_version'),
      iosVersion: s('ios_version'),
      playStoreUrl: s('playstore'),
      appStoreUrl: s('appstore'),
      termsUrl: s('terms_condition_url'),
      termsVersion: s('terms_condition_version'),
      policyUrl: s('policy_url'),
      policyVersion: s('policy_version'),
      isForceUpdate: data['is_force_update'] == true,
      phone: opt('phone'),
      telephone: opt('telephone'),
      email: opt('email'),
      website: opt('website'),
      aboutUs: opt('aboutus'),
      contactPreferences: opt('contact_preferences'),
    );
  }
}
