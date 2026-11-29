import 'dart:io' show Platform;

import '../../app/app_constants.dart' show AppConstants;

/// "device" object sent to /auth/verify.
/// For the real phone model / app version add the device_info_plus and
/// package_info_plus packages and fill them in here.
class DeviceInfo {
  static Map<String, String> toJson({required String installId}) => {
    'installId': installId,
    'platform': Platform.isIOS ? 'ios' : 'android',
    'appVersion': AppConstants.appVersion,
    'osVersion': Platform.operatingSystemVersion,
    'model': 'unknown',
  };
}
