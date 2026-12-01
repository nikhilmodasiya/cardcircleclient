import 'package:flutter/material.dart';

import '../../../app/app_colors.dart' show AppColors;
import '../../../app/app_strings.dart' show AppStrings;

/// Green "You're all set, Aarav" card shown once both steps are done.
class AllSetBanner extends StatelessWidget {
  const AllSetBanner({
    super.key,
    required this.firstName,
    required this.cardCount,
    required this.onTryIt,
    required this.onClose,
  });

  final String firstName;
  final int cardCount;
  final VoidCallback onTryIt;
  final VoidCallback onClose;

  static const _radius = 26.0;

  @override
  Widget build(BuildContext context) {
    final title = firstName.isEmpty
        ? AppStrings.youreAllSet
        : '${AppStrings.youreAllSet}, $firstName';
    final wallet = cardCount == 1
        ? AppStrings.allSetCardInWallet
        : AppStrings.allSetCardsInWallet;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(_radius),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: AppColors.successGradient,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.success.withAlpha(60),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      padding: const EdgeInsets.fromLTRB(18, 22, 18, 18),
      child: Column(
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: const BoxDecoration(
              color: AppColors.surface,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.check_rounded,
              size: 30,
              color: AppColors.success,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.onColor,
              fontSize: 21,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '$cardCount $wallet ${AppStrings.allSetBody}',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.onColor.withAlpha(225),
              fontSize: 14,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Material(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(14),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: onTryIt,
                    child: const SizedBox(
                      height: 46,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.receipt_long_rounded,
                            size: 16,
                            color: AppColors.success,
                          ),
                          SizedBox(width: 8),
                          Text(
                            AppStrings.tryItOnABill,
                            style: TextStyle(
                              color: AppColors.success,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Material(
                color: AppColors.onColor.withAlpha(50),
                borderRadius: BorderRadius.circular(14),
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: onClose,
                  child: const SizedBox(
                    height: 46,
                    width: 72,
                    child: Center(
                      child: Text(
                        AppStrings.close,
                        style: TextStyle(
                          color: AppColors.onColor,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
