import 'package:flutter/material.dart';

import '../../../app/app_colors.dart' show AppColors;
import '../../../app/app_strings.dart' show AppStrings;
import 'gmail_logo.dart';

/// Blue "Fetch from Gmail · Connect →" tile (not connected yet).
class GmailConnectTile extends StatelessWidget {
  const GmailConnectTile({
    super.key,
    required this.onConnect,
    this.isLoading = false,
  });

  final VoidCallback onConnect;
  final bool isLoading; // Google consent / connect call running

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.primaryTint,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: isLoading ? null : onConnect,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 14, 16, 14),
          child: Row(
            children: [
              const GmailLogo(size: 44),
              const SizedBox(width: 12),
              const Expanded(
                child: _TitleBody(
                  title: AppStrings.fetchFromGmail,
                  body: AppStrings.fromYourBankEmails,
                ),
              ),
              const SizedBox(width: 8),
              if (isLoading)
                const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              else
                const Row(
                  children: [
                    Text(
                      AppStrings.connect,
                      style: TextStyle(
                        color: AppColors.primaryColor,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(width: 4),
                    Icon(
                      Icons.arrow_forward_rounded,
                      size: 16,
                      color: AppColors.primaryColor,
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "Reading your inbox 29%" + progress bar + "Notify me when it's done".
class GmailScanCard extends StatelessWidget {
  const GmailScanCard({
    super.key,
    required this.progress,
    required this.onNotifyMe,
  });

  final double progress;
  final VoidCallback onNotifyMe;

  @override
  Widget build(BuildContext context) {
    final percent = (progress * 100).round();
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.primaryTint,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const GmailLogo(size: 44),
              const SizedBox(width: 12),
              const Expanded(
                child: _TitleBody(
                  title: AppStrings.readingYourInbox,
                  body: AppStrings.findingBankEmails,
                ),
              ),
              Text(
                '$percent%',
                style: const TextStyle(
                  color: AppColors.primaryColor,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: TweenAnimationBuilder<double>(
              tween: Tween(end: progress),
              // Smooth between server polls.
              duration: const Duration(milliseconds: 1200),
              builder: (_, value, _) => LinearProgressIndicator(
                value: value,
                minHeight: 5,
                color: AppColors.primaryColor,
                backgroundColor: AppColors.colorWhite.withAlpha(180),
              ),
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            AppStrings.cardsWillShowHere,
            style: TextStyle(color: AppColors.textPrimary, fontSize: 13),
          ),
          const SizedBox(height: 12),
          Material(
            color: AppColors.colorWhite,
            borderRadius: BorderRadius.circular(16),
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: onNotifyMe,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: const BoxDecoration(
                        color: AppColors.primaryTint,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.notifications_rounded,
                        size: 18,
                        color: AppColors.primaryColor,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: _TitleBody(
                        title: AppStrings.notifyMeWhenDone,
                        body: AppStrings.noNeedToWait,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Green "4 cards found in Gmail · Disconnect" tile (scan finished).
class GmailFoundTile extends StatelessWidget {
  const GmailFoundTile({
    super.key,
    required this.count,
    required this.onDisconnect,
  });

  final int count;
  final VoidCallback onDisconnect;

  @override
  Widget build(BuildContext context) {
    final word = count == 1 ? AppStrings.cardFound : AppStrings.cardsFound;
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
      decoration: BoxDecoration(
        color: AppColors.successTint,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: AppColors.colorWhite,
              shape: BoxShape.circle,
            ),
            child: Container(
              width: 24,
              height: 24,
              decoration: const BoxDecoration(
                color: AppColors.colorGreen,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_rounded,
                size: 16,
                color: AppColors.colorWhite,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _TitleBody(
              title: '$count $word ${AppStrings.cardsFoundInGmail}',
              body: AppStrings.checkTheList,
            ),
          ),
          TextButton(
            onPressed: onDisconnect,
            child: const Text(
              AppStrings.disconnect,
              style: TextStyle(
                color: AppColors.primaryColor,
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TitleBody extends StatelessWidget {
  const _TitleBody({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: AppColors.colorBlack,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          body,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: AppColors.textPrimary, fontSize: 13),
        ),
      ],
    );
  }
}
