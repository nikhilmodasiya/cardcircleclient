import 'package:flutter/material.dart';

import '../../../app/app_colors.dart' show AppColors;
import '../../../app/app_strings.dart' show AppStrings;
import '../../../shared/custom_button.dart' show CustomButton;
import 'gmail_logo.dart';

/// "Fetch your cards from Gmail" sheet. Returns true on "Continue with Google".
Future<bool> showGmailConsentSheet(BuildContext context) async {
  final result = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: AppColors.backgroundColor,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (_) => const _GmailConsentSheet(),
  );
  return result ?? false;
}

class _GmailConsentSheet extends StatelessWidget {
  const _GmailConsentSheet();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const GmailLogo(size: 54, radius: 16),
            const SizedBox(height: 18),
            const Text(
              AppStrings.fetchYourCardsFromGmail,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: AppColors.colorBlack,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              AppStrings.gmailSheetBody,
              style: TextStyle(
                fontSize: 15,
                height: 1.4,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: AppColors.colorWhite,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.borderColor),
              ),
              child: const Column(
                children: [
                  _Point(
                    icon: Icons.check_circle_rounded,
                    title: AppStrings.weRead,
                    body: AppStrings.weReadBody,
                  ),
                  Divider(height: 1, color: AppColors.dividerColor),
                  _Point(
                    icon: Icons.lock_rounded,
                    title: AppStrings.weNeverRead,
                    body: AppStrings.weNeverReadBody,
                  ),
                  Divider(height: 1, color: AppColors.dividerColor),
                  _Point(
                    icon: Icons.verified_user_rounded,
                    title: AppStrings.youStayInControl,
                    body: AppStrings.youStayInControlBody,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            CustomButton(
              cMargin: EdgeInsets.zero,
              borderRadius: 18,
              text: AppStrings.continueWithGoogle,
              icon: Icons.g_mobiledata_rounded,
              action: () => Navigator.pop(context, true),
            ),
            const SizedBox(height: 6),
            Center(
              child: TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text(
                  AppStrings.noThanksManual,
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Point extends StatelessWidget {
  const _Point({required this.icon, required this.title, required this.body});

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: AppColors.primaryColor),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.colorBlack,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  body,
                  style: const TextStyle(
                    fontSize: 13,
                    height: 1.35,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
