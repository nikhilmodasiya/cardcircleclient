import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart' show SvgPicture;

import '../app/app_colors.dart' show AppColors;
import '../app/app_strings.dart' show AppStrings;

/// Empty tab: icon + "Cards — coming soon". Replace with the real screen.
class ComingSoon extends StatelessWidget {
  const ComingSoon({super.key, required this.label, required this.iconPath});

  final String label;
  final String iconPath;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SvgPicture.asset(iconPath, width: 40, height: 40),
          const SizedBox(height: 8),
          Text(
            '$label — ${AppStrings.comingSoon}',
            style: const TextStyle(color: AppColors.textHint),
          ),
        ],
      ),
    );
  }
}
