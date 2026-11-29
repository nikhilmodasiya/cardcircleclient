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
  static const _green = Color(0xFF1A9A52);
  static const _teal = Color(0xFF27C2A0);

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
          colors: [_green, _teal],
        ),
        boxShadow: [
          BoxShadow(
            color: _green.withAlpha(60),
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
              color: AppColors.colorWhite,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.check_rounded, size: 30, color: _green),
          ),
          const SizedBox(height: 12),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.colorWhite,
              fontSize: 21,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '$cardCount $wallet ${AppStrings.allSetBody}',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.colorWhite.withAlpha(225),
              fontSize: 14,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Material(
                  color: AppColors.colorWhite,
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
                            color: _green,
                          ),
                          SizedBox(width: 8),
                          Text(
                            AppStrings.tryItOnABill,
                            style: TextStyle(
                              color: _green,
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
                color: AppColors.colorWhite.withAlpha(50),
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
                          color: AppColors.colorWhite,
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
