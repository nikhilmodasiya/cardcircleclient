import 'dart:async' show Timer;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/app_constants.dart' show AppConstants;
import '../../../app/app_strings.dart' show AppStrings;
import '../../../core/network/auth_image_cache.dart';
import '../../../core/utils/message_utils.dart';
import '../../config/provider/config_provider.dart';
import '../domain/repo/auth_repo.dart';
import '../models/user_model.dart';

/// Where the user is in the auth flow. The router reads this to pick the screen.
enum AuthStatus {
  checking, // app start: GET /config + reading saved session -> splash
  forceUpdate, // installed version is too old -> force update screen
  loggedOut, // login / otp screens
  needsProfile, // new user -> create profile screen
  onboarding, // profile just created -> intro screens, then dashboard
  loggedIn, // dashboard
}

/// Every value the auth screens need. Screens only READ this.
class AuthState {
  const AuthState({
    this.status = AuthStatus.checking,
    this.isLoading = false,
    this.isMobileValid = false,
    this.showMobileStatus = false,
    this.isOtpComplete = false,
    this.challengeId,
    this.resendSeconds = 0,
    this.user,
  });

  final AuthStatus status;
  final bool isLoading; // button loader
  final bool isMobileValid; // green / red dot + Continue enabled
  final bool showMobileStatus; // show the dot only after typing
  final bool isOtpComplete; // all 6 digits typed -> Verify enabled
  final String? challengeId; // from /auth/otp, needed by verify + resend
  final int resendSeconds; // countdown for "Resend in 0:24"
  final UserModel? user;

  bool get canResend => resendSeconds == 0;

  AuthState copyWith({
    AuthStatus? status,
    bool? isLoading,
    bool? isMobileValid,
    bool? showMobileStatus,
    bool? isOtpComplete,
    String? challengeId,
    int? resendSeconds,
    UserModel? user,
  }) {
    return AuthState(
      status: status ?? this.status,
      isLoading: isLoading ?? this.isLoading,
      isMobileValid: isMobileValid ?? this.isMobileValid,
      showMobileStatus: showMobileStatus ?? this.showMobileStatus,
      isOtpComplete: isOtpComplete ?? this.isOtpComplete,
      challengeId: challengeId ?? this.challengeId,
      resendSeconds: resendSeconds ?? this.resendSeconds,
      user: user ?? this.user,
    );
  }
}

/// Old Provider:  `class AuthProvider extends ChangeNotifier`
/// Riverpod:      `class AuthNotifier extends Notifier<AuthState>`
///
/// Instead of `isLoading = true; notifyListeners();`
/// you write      `state = state.copyWith(isLoading: true);`
class AuthNotifier extends Notifier<AuthState> {
  // Controllers live here, not in the screen.
  final mobileController = kDebugMode
      ? TextEditingController(text: '9999999999')
      : TextEditingController();
  final otpController = TextEditingController();
  Timer? _resendTimer;

  AuthRepo get _repo => ref.read(authRepoProvider);

  @override
  AuthState build() {
    ref.onDispose(() {
      _resendTimer?.cancel();
      mobileController.dispose();
      otpController.dispose();
    });
    _init();
    return const AuthState();
  }

  // ---------------- App start ----------------

  /// 1. GET /config -> stop here if a force update is required.
  /// 2. Otherwise restore the saved session.
  Future<void> _init() async {
    var mustUpdate = false;
    try {
      mustUpdate = await ref.read(configProvider.notifier).load();
    } catch (_) {
      // Never get stuck on the splash screen because of the config check.
    }
    if (!ref.mounted) return;
    if (mustUpdate) {
      state = state.copyWith(status: AuthStatus.forceUpdate);
      return;
    }
    await _restoreSession();
  }

  /// Session is saved in secure storage, so it survives app restarts.
  /// 1. Decide the screen from the saved session (instant, works offline).
  /// 2. Load the user from GET /me in the background.
  Future<void> _restoreSession() async {
    final hasSession = await _repo.hasSession();
    final profileComplete = await _repo.isProfileComplete();
    if (!ref.mounted) return;

    if (!hasSession) {
      state = state.copyWith(status: AuthStatus.loggedOut);
      return;
    }
    state = state.copyWith(
      status: profileComplete ? AuthStatus.loggedIn : AuthStatus.needsProfile,
    );
    await loadUser();
  }

  /// GET /me. Also fixes the screen if the server says something different
  /// (e.g. profile finished on another device).
  /// An expired access token is refreshed automatically by AuthInterceptor.
  Future<void> loadUser() async {
    final result = await _repo.getMe();
    if (!ref.mounted || state.status == AuthStatus.loggedOut) return;
    // Watching the intro screens -> keep them; only refresh the user.
    if (state.status == AuthStatus.onboarding) {
      result.fold((user) => state = state.copyWith(user: user), (_) {});
      return;
    }

    result.fold(
      (user) => state = state.copyWith(
        user: user,
        status: user.isProfileComplete
            ? AuthStatus.loggedIn
            : AuthStatus.needsProfile,
      ),
      (_) {}, // no internet etc. -> stay logged in, try again later
    );
  }

  // ---------------- Login screen ----------------

  void onMobileChanged(String value) {
    state = state.copyWith(
      showMobileStatus: value.isNotEmpty,
      isMobileValid: value.length == AppConstants.mobileNumberLength,
    );
  }

  /// Continue button -> POST /auth/otp.
  /// Returns true when the OTP was sent, so the screen can open /otp.
  /// (Navigation stays in the screen: routerProvider depends on authProvider,
  /// so authProvider must not read routerProvider -> CircularDependencyError.)
  Future<bool> sendOtp() async {
    if (state.isLoading) return false;

    final mobile = mobileController.text.trim();
    if (mobile.length != AppConstants.mobileNumberLength) {
      state = state.copyWith(showMobileStatus: true, isMobileValid: false);
      MessageUtils().showErrorMessage(AppStrings.enterValidMobile);
      return false;
    }

    state = state.copyWith(isLoading: true);
    final result = await _repo.sendOtp(mobile: mobile);
    if (!ref.mounted) return false;

    return result.fold(
      (otp) {
        state = state.copyWith(isLoading: false, challengeId: otp.challengeId);
        _clearOtp();
        _startResendTimer(otp.resendAfter);
        MessageUtils().showSuccessMessage(otp.message);
        return true;
      },
      (error) {
        state = state.copyWith(isLoading: false);
        MessageUtils().showErrorMessage(error.message);
        return false;
      },
    );
  }

  // ---------------- OTP screen ----------------

  /// Called on every digit. Verifies automatically when all 6 are typed.
  void onOtpChanged(String value) {
    final complete = value.length == AppConstants.otpLength;
    state = state.copyWith(isOtpComplete: complete);
    if (complete) verifyOtp();
  }

  /// "Resend" -> POST /auth/otp/resend
  Future<void> resendOtp() async {
    if (!state.canResend || state.isLoading) return;

    state = state.copyWith(isLoading: true);
    final result = await _repo.resendOtp(challengeId: state.challengeId ?? '');
    if (!ref.mounted) return;

    result.fold(
      (otp) {
        state = state.copyWith(isLoading: false, challengeId: otp.challengeId);
        _clearOtp();
        _startResendTimer(otp.resendAfter);
        MessageUtils().showSuccessMessage(otp.message);
      },
      (error) {
        state = state.copyWith(isLoading: false);
        // OTP_RESEND_TOO_SOON -> server says how long to wait.
        if (error.retryAfterSec != null) {
          _startResendTimer(error.retryAfterSec!);
        }
        MessageUtils().showErrorMessage(error.message);
      },
    );
  }

  /// Verify -> POST /auth/verify (session saved by the repo)
  ///   isNew true  -> create profile screen
  ///   isNew false -> dashboard
  /// The router moves to the right screen when `status` changes.
  Future<void> verifyOtp() async {
    if (state.isLoading) return;

    final code = otpController.text.trim();
    if (code.length != AppConstants.otpLength) {
      MessageUtils().showErrorMessage(AppStrings.enterValidOtp);
      return;
    }

    state = state.copyWith(isLoading: true);
    final config = ref.read(configProvider); // versions from GET /config
    final result = await _repo.verifyOtp(
      challengeId: state.challengeId ?? '',
      code: code,
      termsVersion: config.termsVersion,
      privacyVersion: config.privacyVersion,
    );
    if (!ref.mounted) return;

    result.fold(
      (verify) {
        _resendTimer?.cancel();
        _clearOtp();
        mobileController.clear();
        state = state.copyWith(
          isLoading: false,
          showMobileStatus: false,
          isMobileValid: false,
          status: verify.isNew ? AuthStatus.needsProfile : AuthStatus.loggedIn,
        );
        MessageUtils().showSuccessMessage(verify.message);
        if (!verify.isNew) loadUser(); // name etc. for the dashboard
      },
      (error) {
        state = state.copyWith(isLoading: false);
        _clearOtp(); // wrong / expired code -> let them type again
        MessageUtils().showErrorMessage(error.message);
      },
    );
  }

  void _clearOtp() {
    otpController.clear();
    state = state.copyWith(isOtpComplete: false);
  }

  void _startResendTimer(int seconds) {
    _resendTimer?.cancel();
    state = state.copyWith(resendSeconds: seconds);
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      final left = state.resendSeconds - 1;
      state = state.copyWith(resendSeconds: left < 0 ? 0 : left);
      if (left <= 0) timer.cancel();
    });
  }

  // ---------------- Create profile ----------------

  /// Replace the user (e.g. after a photo upload / removal).
  void updateUser(UserModel user) => state = state.copyWith(user: user);

  /// Called by createProfileProvider after PUT /me succeeds.
  /// New users see the onboarding screens before the dashboard.
  void onProfileCreated(UserModel user) {
    state = state.copyWith(status: AuthStatus.onboarding, user: user);
  }

  /// Skip / Get started on the onboarding screens -> dashboard.
  void finishOnboarding() {
    if (state.status != AuthStatus.onboarding) return;
    state = state.copyWith(status: AuthStatus.loggedIn);
  }

  // ---------------- Logout / delete ----------------

  /// POST /auth/logout, then clear the device session -> login screen.
  Future<void> logout() async {
    if (state.isLoading) return;
    state = state.copyWith(isLoading: true);
    await _repo.logout();
    if (!ref.mounted) return;
    _resetToLogin();
  }

  /// POST /auth/delete-account -> login screen.
  Future<void> deleteAccount() async {
    if (state.isLoading) return;
    state = state.copyWith(isLoading: true);
    final result = await _repo.deleteAccount();
    if (!ref.mounted) return;

    result.fold(
      (deleted) {
        _resetToLogin();
        final date = deleted.scheduledFor?.toLocal();
        MessageUtils().showSuccessMessage(
          date == null
              ? deleted.message
              : '${deleted.message} for ${date.day}/${date.month}/${date.year}. '
                    '${deleted.cancelBy}',
        );
      },
      (error) {
        state = state.copyWith(isLoading: false);
        MessageUtils().showErrorMessage(error.message);
      },
    );
  }

  /// Called by dio_provider when the server rejects the refresh token
  /// (REFRESH_INVALID). Device-only: calling the logout API here would loop.
  Future<void> forceLogout() async {
    if (state.status == AuthStatus.loggedOut ||
        state.status == AuthStatus.forceUpdate) {
      return;
    }
    await _repo.clearSession();
    if (!ref.mounted) return;
    _resetToLogin();
    MessageUtils().showErrorMessage(AppStrings.sessionExpired);
  }

  void _resetToLogin() {
    _resendTimer?.cancel();
    mobileController.clear();
    otpController.clear();
    // Private photos must not survive into the next user's session.
    clearAuthImageCache(ref);
    state = const AuthState(status: AuthStatus.loggedOut); // router -> /login
  }
}

/// Screen usage:
///   ref.watch(authProvider)            -> read values, rebuilds on change
///   ref.read(authProvider.notifier)    -> call methods (sendOtp, verifyOtp...)
final authProvider = NotifierProvider<AuthNotifier, AuthState>(
  AuthNotifier.new,
);
