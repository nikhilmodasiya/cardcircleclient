import 'package:flutter/material.dart';

import '../../../app/app_colors.dart' show AppColors;
import '../../../app/app_dimens.dart' show AppDimens;
import '../../../shared/initials_avatar.dart' show InitialsAvatar;
import '../../../shared/profile_photo.dart' show ProfilePhoto;

/// Figma "06 · Home" header (page-h):
/// big title on the left, bell (42px, red badge) + avatar (40px) on the right.
class DashboardAppBar extends StatelessWidget {
  const DashboardAppBar({
    super.key,
    required this.title,
    required this.initials,
    this.photoUrl,
    this.localPhotoPath,
    this.isPhotoLoading = false,
    required this.unreadNotifications,
    this.onBellTap,
    this.onAvatarTap,
    this.onAddTap,
  });

  final String title;
  final String initials;
  final String? photoUrl; // cached network photo, initials if null/broken
  final String? localPhotoPath; // just picked, while uploading
  final bool isPhotoLoading;
  final int unreadNotifications;
  final VoidCallback? onBellTap;
  final VoidCallback? onAvatarTap;

  /// When set, a "+" button replaces the bell (Cards tab -> add cards).
  final VoidCallback? onAddTap;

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
                color: AppColors.textHeading,
              ),
            ),
          ),
          if (onAddTap != null)
            _CircleIconButton(icon: Icons.add_rounded, onTap: onAddTap)
          else
            _BellButton(count: unreadNotifications, onTap: onBellTap),
          const SizedBox(width: 6),
          GestureDetector(
            onTap: onAvatarTap,
            child: ProfilePhoto(
              size: 40,
              photoUrl: photoUrl,
              localPath: localPhotoPath,
              isLoading: isPhotoLoading,
              placeholder: InitialsAvatar(initials: initials, size: 40),
            ),
          ),
        ],
      ),
    );
  }
}

/// White 42px circle with a thin border (bell / "+").
class _CircleIconButton extends StatelessWidget {
  const _CircleIconButton({required this.icon, this.onTap});

  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      shape: const CircleBorder(side: BorderSide(color: AppColors.borderColor)),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox.square(
          dimension: 42,
          child: Icon(icon, size: 24, color: AppColors.textHeading),
        ),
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
              color: AppColors.surface,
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
                  color: AppColors.error,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.backgroundColor,
                    width: 2,
                  ),
                ),
                child: Text(
                  count > 9 ? '9+' : '$count',
                  style: const TextStyle(
                    color: AppColors.onColor,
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
