import 'package:flutter/gestures.dart' show TapGestureRecognizer;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/app_colors.dart' show AppColors;
import '../../../app/app_dimens.dart' show AppDimens;
import '../../../app/app_strings.dart' show AppStrings;
import '../../../shared/custom_button.dart' show CustomButton;
import '../../../shared/mobile_number_field.dart' show MobileNumberField;
import '../../config/provider/config_provider.dart';
import '../provider/auth_provider.dart';

/// Figma "02 · Login". No variables here: everything comes from authProvider.
/// Spacing below = Figma positions (frame 390 x 844, status bar 47).
class LoginScreen extends ConsumerWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authProvider); // values (rebuilds on change)
    final authNotifier = ref.read(authProvider.notifier); // methods

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppDimens.screenPadding,
            33, // logo at y=80
            AppDimens.screenPadding,
            24,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const _AppLogo(),
              const SizedBox(height: 20),
              const _WelcomeTitle(),
              const SizedBox(height: 10),
              const Text(
                AppStrings.loginSubtitle,
                style: TextStyle(
                  color: AppColors.textHint,
                  fontSize: 15,
                  height: 1.47, // 2 lines = 44px
                ),
              ),
              const SizedBox(height: 30),
              MobileNumberField(
                controller: authNotifier.mobileController,
                enabled: !auth.isLoading,
                isValid: auth.isMobileValid,
                showStatus: auth.showMobileStatus,
                onChanged: authNotifier.onMobileChanged,
                onSubmitted: (_) => _sendOtp(context, authNotifier),
              ),
              const SizedBox(height: 20),
              CustomButton(
                cMargin: EdgeInsets.zero,
                text: AppStrings.continueText,
                trailingIcon: Icons.arrow_forward,
                isEnabled: auth.isMobileValid,
                disabledColor: AppColors.primaryDisabled,
                showLoader: auth.isLoading,
                action: () => _sendOtp(context, authNotifier),
              ),
              const SizedBox(height: 28),
              const _TermsText(),
            ],
          ),
        ),
      ),
    );
  }

  /// OTP sent -> open the OTP screen.
  Future<void> _sendOtp(BuildContext context, AuthNotifier authNotifier) async {
    final sent = await authNotifier.sendOtp();
    if (sent && context.mounted) context.push('/otp');
  }
}

/// Replace with the real logo asset when you have it.
class _AppLogo extends StatelessWidget {
  const _AppLogo();

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        width: 52,
        height: 52,
        decoration: BoxDecoration(
          color: AppColors.primaryColor,
          borderRadius: BorderRadius.circular(14),
        ),
        child: const Icon(
          Icons.radio_button_checked,
          color: AppColors.colorWhite,
        ),
      ),
    );
  }
}

class _WelcomeTitle extends StatelessWidget {
  const _WelcomeTitle();

  @override
  Widget build(BuildContext context) {
    const style = TextStyle(
      fontSize: 32,
      height: 1.12, // 2 lines = 74px
      fontWeight: FontWeight.bold,
      color: AppColors.colorBlack,
    );
    return RichText(
      text: TextSpan(
        text: '${AppStrings.welcomeMessageLogin1}\n',
        style: style,
        children: [
          TextSpan(text: AppStrings.welcomeMessageLogin2),
          TextSpan(
            text: AppStrings.welcomeMessageLogin3,
            style: style.copyWith(color: AppColors.primaryColor),
          ),
        ],
      ),
    );
  }
}

/// Terms / Privacy Policy open the URLs from GET /config.
class _TermsText extends ConsumerStatefulWidget {
  const _TermsText();

  @override
  ConsumerState<_TermsText> createState() => _TermsTextState();
}

class _TermsTextState extends ConsumerState<_TermsText> {
  late final _termsTap = TapGestureRecognizer()
    ..onTap = ref.read(configProvider.notifier).openTerms;
  late final _privacyTap = TapGestureRecognizer()
    ..onTap = ref.read(configProvider.notifier).openPrivacy;

  @override
  void dispose() {
    _termsTap.dispose();
    _privacyTap.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const bold = TextStyle(
      color: AppColors.primaryColor,
      fontWeight: FontWeight.w600,
    );
    return Text.rich(
      TextSpan(
        text: AppStrings.termsPrefix,
        children: [
          TextSpan(text: AppStrings.terms, style: bold, recognizer: _termsTap),
          const TextSpan(text: AppStrings.and),
          TextSpan(
            text: AppStrings.privacyPolicy,
            style: bold,
            recognizer: _privacyTap,
          ),
          const TextSpan(text: '.'),
        ],
      ),
      textAlign: TextAlign.center,
      style: const TextStyle(color: AppColors.textHint, fontSize: 12),
    );
  }
}
