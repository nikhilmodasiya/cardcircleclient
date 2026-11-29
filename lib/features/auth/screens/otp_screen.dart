import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/app_colors.dart' show AppColors;
import '../../../app/app_constants.dart' show AppConstants;
import '../../../app/app_strings.dart' show AppStrings;
import '../../../shared/circle_back_button.dart' show CircleBackButton;
import '../../../shared/custom_button.dart' show CustomButton;
import '../../../shared/otp_field.dart' show OtpField;
import '../provider/auth_provider.dart';

/// Figma "03 · Verify OTP". No variables here: everything comes from authProvider.
class OtpScreen extends ConsumerWidget {
  const OtpScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authProvider);
    final authNotifier = ref.read(authProvider.notifier);
    final mobile = authNotifier.mobileController.text;
    // "+91 98765 43210"
    final phone = mobile.length == AppConstants.mobileNumberLength
        ? '${AppConstants.indiaDialCode} ${mobile.substring(0, 5)} ${mobile.substring(5)}'
        : '${AppConstants.indiaDialCode} $mobile';

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CircleBackButton(
                onPressed: auth.isLoading ? null : () => context.pop(),
              ),
              const SizedBox(height: 24),
              const Text(
                AppStrings.verifyYourNumber,
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: AppColors.colorBlack,
                ),
              ),
              const SizedBox(height: 8),
              Text.rich(
                TextSpan(
                  text: AppStrings.codeSentTo,
                  children: [
                    TextSpan(
                      text: phone,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                style: const TextStyle(color: AppColors.textHint, fontSize: 14),
              ),
              const SizedBox(height: 32),
              OtpField(
                controller: authNotifier.otpController,
                length: AppConstants.otpLength,
                enabled: !auth.isLoading,
                onChanged: authNotifier.onOtpChanged,
              ),
              const SizedBox(height: 16),
              Align(
                alignment: Alignment.centerLeft,
                child: auth.canResend
                    ? TextButton(
                        style: TextButton.styleFrom(padding: EdgeInsets.zero),
                        onPressed: auth.isLoading
                            ? null
                            : authNotifier.resendOtp,
                        child: const Text(
                          AppStrings.resendCode,
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                      )
                    : Text(
                        // "Resend in 0:24"
                        '${AppStrings.resendIn} ${auth.resendSeconds ~/ 60}:'
                        '${(auth.resendSeconds % 60).toString().padLeft(2, '0')}',
                        style: const TextStyle(
                          color: AppColors.textHint,
                          fontSize: 13,
                        ),
                      ),
              ),
              const SizedBox(height: 24),
              CustomButton(
                cMargin: EdgeInsets.zero,
                text: AppStrings.verifyAndContinue,
                trailingIcon: Icons.arrow_forward,
                isEnabled: auth.isOtpComplete,
                disabledColor: AppColors.primaryDisabled,
                showLoader: auth.isLoading,
                action: authNotifier.verifyOtp,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
