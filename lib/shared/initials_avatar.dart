import 'package:flutter/material.dart';

import '../app/app_colors.dart' show AppColors;

/// Blue circle with the user's initials. Placeholder for [ProfilePhoto]
/// when there is no photo (or it fails to load).
class InitialsAvatar extends StatelessWidget {
  const InitialsAvatar({super.key, required this.initials, required this.size});

  final String initials;
  final double size;

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: size / 2,
      backgroundColor: AppColors.primaryColor,
      child: Text(
        initials,
        style: TextStyle(
          color: AppColors.colorWhite,
          fontSize: size * 0.35, // 40 -> 14
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
