import 'dart:io' show Platform;

import 'package:flutter/services.dart';

import '../../app/app_constants.dart' show AppConstants;

/// "device" object sent to /auth/verify.
///
/// The phone model comes from a tiny in-app platform channel
/// (AppDelegate.swift / MainActivity.kt) instead of device_info_plus, so the
/// build doesn't depend on a specific Xcode SDK version.
class DeviceInfo {
  static const _channel = MethodChannel('cardcircle/device_info');

  static String? _cachedModel;

  static Future<String> _model() async {
    if (_cachedModel != null) return _cachedModel!;
    try {
      _cachedModel = await _channel.invokeMethod<String>('getModel');
    } on PlatformException {
      _cachedModel = null;
    } on MissingPluginException {
      _cachedModel = null;
    }
    return _cachedModel ?? 'unknown';
  }

  static String? _cachedAppVersion;

  /// Installed app version as "name+build", e.g. "1.0.1+1".
  /// Falls back to [AppConstants.appVersion] if the channel isn't available.
  static Future<String> appVersion() async {
    if (_cachedAppVersion != null) return _cachedAppVersion!;
    try {
      _cachedAppVersion = await _channel.invokeMethod<String>('getAppVersion');
    } on PlatformException {
      _cachedAppVersion = null;
    } on MissingPluginException {
      _cachedAppVersion = null;
    }
    return _cachedAppVersion ?? AppConstants.appVersion;
  }

  static Future<Map<String, String>> toJson({
    required String installId,
  }) async => {
    'installId': installId,
    'platform': Platform.isIOS ? 'ios' : 'android',
    'appVersion': (await appVersion()).split('+').first, // e.g. "1.0.1"
    'osVersion': Platform.operatingSystemVersion,
    'model': await _model(),
  };
}
