import 'package:flutter/material.dart';

import '../../../app/app_colors.dart' show AppColors;
import '../../../app/app_dimens.dart' show AppDimens;

/// Figma "06 · Home" header (page-h):
/// big title on the left, bell (42px, red badge) + avatar (40px) on the right.
class DashboardAppBar extends StatelessWidget {
  const DashboardAppBar({
    super.key,
    required this.title,
    required this.initials,
    required this.unreadNotifications,
    this.onBellTap,
    this.onAvatarTap,
  });

  final String title;
  final String initials;
  final int unreadNotifications;
  final VoidCallback? onBellTap;
  final VoidCallback? onAvatarTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      // Header at y=55 -> 8px under the status bar.
      padding: const EdgeInsets.fromLTRB(
        AppDimens.screenPadding,
        8,
        AppDimens.screenPadding,
        8,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 32,
                height: 1.2,
                fontWeight: FontWeight.bold,
                color: AppColors.colorBlack,
              ),
            ),
          ),
          _BellButton(count: unreadNotifications, onTap: onBellTap),
          const SizedBox(width: 6),
          _Avatar(initials: initials, onTap: onAvatarTap),
        ],
      ),
    );
  }
}

class _BellButton extends StatelessWidget {
  const _BellButton({required this.count, this.onTap});

  final int count;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 45,
      height: 45,
      child: Stack(
        children: [
          Positioned(
            left: 0,
            bottom: 0,
            child: Material(
              color: AppColors.colorWhite,
              shape: const CircleBorder(
                side: BorderSide(color: AppColors.borderColor),
              ),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: onTap,
                child: const SizedBox.square(
                  dimension: 42,
                  child: Icon(
                    Icons.notifications_none_rounded,
                    size: 20,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ),
          ),
          if (count > 0)
            Positioned(
              right: 0,
              top: 0,
              child: Container(
                width: 18,
                height: 18,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.colorRed,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.backgroundColor,
                    width: 2,
                  ),
                ),
                child: Text(
                  count > 9 ? '9+' : '$count',
                  style: const TextStyle(
                    color: AppColors.colorWhite,
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.initials, this.onTap});

  final String initials;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: CircleAvatar(
        radius: 20, // 40px
        backgroundColor: AppColors.primaryColor,
        child: Text(
          initials,
          style: const TextStyle(
            color: AppColors.colorWhite,
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
