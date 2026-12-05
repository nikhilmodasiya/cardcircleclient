import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/app_colors.dart' show AppColors;
import '../../../app/app_constants.dart' show AppConstants;
import '../../../app/app_dimens.dart' show AppDimens;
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
    // "+91 ••••• •3210": only the last 4 digits are shown.
    final masked = mobile.length > 4
        ? '•' * (mobile.length - 4) + mobile.substring(mobile.length - 4)
        : mobile;
    final phone = masked.length == AppConstants.mobileNumberLength
        ? '${AppConstants.indiaDialCode} ${masked.substring(0, 5)} ${masked.substring(5)}'
        : '${AppConstants.indiaDialCode} $masked';

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppDimens.screenPadding,
            9, // back button at y=56
            AppDimens.screenPadding,
            24,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CircleBackButton(
                onPressed: auth.isLoading ? null : () => context.pop(),
              ),
              const SizedBox(height: 20),
              const Text(
                AppStrings.verifyYourNumber,
                style: TextStyle(
                  fontSize: 30,
                  height: 1.2,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textHeading,
                ),
              ),
              const SizedBox(height: 11),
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
                style: const TextStyle(
                  color: AppColors.textHint,
                  fontSize: 14,
                  height: 1.2, // 17px line
                ),
              ),
              const SizedBox(height: 33),
              OtpField(
                controller: authNotifier.otpController,
                length: AppConstants.otpLength,
                enabled: !auth.isLoading,
                onChanged: authNotifier.onOtpChanged,
              ),
              const SizedBox(height: 22),
              Align(
                alignment: Alignment.centerLeft,
                child: auth.canResend
                    ? GestureDetector(
                        onTap: auth.isLoading ? null : authNotifier.resendOtp,
                        child: const Text(
                          AppStrings.resendCode,
                          style: TextStyle(
                            color: AppColors.textLink,
                            fontSize: 13,
                            height: 1.23,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      )
                    : Text.rich(
                        // "Resend in 0:24"
                        TextSpan(
                          text: '${AppStrings.resendIn} ',
                          children: [
                            TextSpan(
                              text:
                                  '${auth.resendSeconds ~/ 60}:'
                                  '${(auth.resendSeconds % 60).toString().padLeft(2, '0')}',
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        style: const TextStyle(
                          color: AppColors.textHint,
                          fontSize: 13,
                          height: 1.23, // 16px line
                        ),
                      ),
              ),
              const SizedBox(height: 26),
              CustomButton(
                cMargin: EdgeInsets.zero,
                text: AppStrings.verifyAndContinue,
                trailingIcon: Icons.arrow_forward,
                isEnabled: auth.isOtpComplete,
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
