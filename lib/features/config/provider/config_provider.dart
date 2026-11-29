import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app/app_constants.dart' show AppConstants;
import '../../../app/app_strings.dart' show AppStrings;
import '../../../core/utils/device_info.dart';
import '../../../core/utils/message_utils.dart';
import '../../../core/utils/version_utils.dart';
import '../domain/repo/config_repo.dart';
import '../models/app_config.dart';

class ConfigState {
  const ConfigState({this.config, this.currentVersion});

  final AppConfig? config; // null until GET /config succeeds
  final String? currentVersion; // installed version, e.g. "1.0.0+1"

  /// Server version is newer than the installed one.
  bool get isUpdateAvailable {
    final latest = config?.latestVersion ?? '';
    final current = currentVersion ?? '';
    if (!VersionUtils.isValid(latest) || !VersionUtils.isValid(current)) {
      return false;
    }
    return VersionUtils.isOlder(current, latest);
  }

  /// Block the app: server forces the update AND this install is outdated.
  bool get isForceUpdateRequired =>
      (config?.isForceUpdate ?? false) && isUpdateAvailable;

  /// Sent as consents in /auth/verify. Falls back to the bundled versions
  /// when the config call failed (e.g. no internet at app start).
  String get termsVersion =>
      _orDefault(config?.termsVersion, AppConstants.termsVersion);
  String get privacyVersion =>
      _orDefault(config?.policyVersion, AppConstants.privacyVersion);

  static String _orDefault(String? v, String fallback) =>
      (v == null || v.isEmpty) ? fallback : v;
}

class ConfigNotifier extends Notifier<ConfigState> {
  @override
  ConfigState build() => const ConfigState();

  /// GET /config. Called on the splash screen BEFORE the session check.
  /// Returns true when the user must update before using the app.
  /// If the call fails we don't block the user: they continue normally.
  Future<bool> load() async {
    final (result, current) = await (
      ref.read(configRepoProvider).getConfig(),
      DeviceInfo.appVersion(),
    ).wait;
    if (!ref.mounted) return false;

    state = ConfigState(
      config: result.isLeft ? result.getLeft() : state.config,
      currentVersion: current,
    );
    return state.isForceUpdateRequired;
  }

  /// "Update now" -> Play Store / App Store.
  Future<void> openStore() => _open(state.config?.storeUrl);
  Future<void> openTerms() => _open(state.config?.termsUrl);
  Future<void> openPrivacy() => _open(state.config?.policyUrl);

  Future<void> _open(String? url) async {
    final uri = Uri.tryParse(url ?? '');
    var ok = false;
    if (uri != null && uri.hasScheme) {
      try {
        ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
      } catch (_) {
        ok = false; // no browser / store app on the device
      }
    }
    if (!ok) MessageUtils().showErrorMessage(AppStrings.cannotOpenLink);
  }
}

final configProvider = NotifierProvider<ConfigNotifier, ConfigState>(
  ConfigNotifier.new,
);
