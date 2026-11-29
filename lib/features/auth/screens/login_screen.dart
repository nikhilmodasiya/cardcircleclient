import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/app_colors.dart' show AppColors;
import '../../../app/app_strings.dart' show AppStrings;
import '../../../shared/custom_button.dart' show CustomButton;
import '../../../shared/mobile_number_field.dart' show MobileNumberField;
import '../provider/auth_provider.dart';

/// Figma "02 · Login". No variables here: everything comes from authProvider.
class LoginScreen extends ConsumerWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authProvider); // values (rebuilds on change)
    final authNotifier = ref.read(authProvider.notifier); // methods

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const _AppLogo(),
              const SizedBox(height: 24),
              const _WelcomeTitle(),
              const SizedBox(height: 12),
              const Text(
                AppStrings.loginSubtitle,
                style: TextStyle(
                  color: AppColors.textHint,
                  fontSize: 14,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 32),
              MobileNumberField(
                controller: authNotifier.mobileController,
                enabled: !auth.isLoading,
                isValid: auth.isMobileValid,
                showStatus: auth.showMobileStatus,
                onChanged: authNotifier.onMobileChanged,
                onSubmitted: (_) => _sendOtp(context, authNotifier),
              ),
              const SizedBox(height: 16),
              CustomButton(
                cMargin: EdgeInsets.zero,
                text: AppStrings.continueText,
                trailingIcon: Icons.arrow_forward,
                isEnabled: auth.isMobileValid,
                disabledColor: AppColors.primaryDisabled,
                showLoader: auth.isLoading,
                action: () => _sendOtp(context, authNotifier),
              ),
              const SizedBox(height: 24),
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
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: AppColors.primaryColor,
          borderRadius: BorderRadius.circular(12),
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
      fontSize: 30,
      height: 1.15,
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

class _TermsText extends StatelessWidget {
  const _TermsText();

  @override
  Widget build(BuildContext context) {
    const bold = TextStyle(
      color: AppColors.primaryColor,
      fontWeight: FontWeight.w600,
    );
    return Text.rich(
      const TextSpan(
        text: AppStrings.termsPrefix,
        children: [
          TextSpan(text: AppStrings.terms, style: bold),
          TextSpan(text: AppStrings.and),
          TextSpan(text: AppStrings.privacyPolicy, style: bold),
        ],
      ),
      textAlign: TextAlign.center,
      style: const TextStyle(color: AppColors.textHint, fontSize: 12),
    );
  }
}
