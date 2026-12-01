import 'package:flutter/material.dart';

import '../../../app/app_colors.dart' show AppColors;

/// "Your circle (5)" / "Best card for the bill" heading on Home.
class HomeSectionTitle extends StatelessWidget {
  const HomeSectionTitle(this.text, {super.key, this.count});

  final String text;
  final int? count; // small blue badge after the title

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(2, 0, 2, 12),
      child: Row(
        children: [
          Text(
            text,
            style: const TextStyle(
              color: AppColors.textHeading,
              fontSize: 20,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.3,
            ),
          ),
          if (count != null) ...[
            const SizedBox(width: 8),
            Container(
              constraints: const BoxConstraints(minWidth: 24),
              height: 24,
              padding: const EdgeInsets.symmetric(horizontal: 7),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.primaryTint,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '$count',
                style: const TextStyle(
                  color: AppColors.primaryColor,
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
