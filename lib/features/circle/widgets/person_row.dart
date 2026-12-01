import 'package:flutter/material.dart';

import '../../../app/app_colors.dart' show AppColors;
import '../../../app/app_strings.dart' show AppStrings;
import '../../../shared/app_network_image.dart' show AppNetworkImage;
import '../models/circle_person.dart';

/// Coloured circle with initials (contacts have no photos yet).
class PersonAvatar extends StatelessWidget {
  const PersonAvatar({
    super.key,
    required this.initials,
    required this.color,
    this.size = 40,
    this.borderColor,
    this.photoUrl,
  });

  final String initials;
  final Color color;
  final String? photoUrl; // shown when set, initials while loading / broken
  final double size;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final initialsCircle = _initials();
    if (photoUrl == null) return initialsCircle;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: borderColor == null
            ? null
            : Border.all(color: borderColor!, width: size * 0.07),
      ),
      child: AppNetworkImage(
        url: photoUrl,
        width: size,
        height: size,
        isCircle: true,
        placeholder: initialsCircle,
        errorWidget: initialsCircle,
      ),
    );
  }

  Widget _initials() {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: borderColor == null
            ? null
            : Border.all(color: borderColor!, width: size * 0.07),
      ),
      child: Text(
        initials.toUpperCase(),
        style: TextStyle(
          color: AppColors.textPrimary,
          fontSize: size * 0.36,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

/// Name, @username / phone and a Follow / Requested / Invite button.
class PersonRow extends StatelessWidget {
  const PersonRow({
    super.key,
    required this.person,
    required this.isRequested,
    this.isFollowing = false,
    required this.isInvited,
    required this.onFollow,
    required this.onInvite,
  });

  final CirclePerson person;
  final bool isRequested;
  final bool isFollowing; // approved: "Following", no action
  final bool isInvited;
  final VoidCallback onFollow;
  final VoidCallback onInvite;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      child: Row(
        children: [
          PersonAvatar(
            initials: person.initials,
            color: person.color,
            photoUrl: person.photoUrl,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  person.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textHeading,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  person.subtitle,
                  style: const TextStyle(
                    color: AppColors.textHint,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          _action(),
        ],
      ),
    );
  }

  Widget _action() {
    if (!person.isOnApp) {
      return PillButton(
        label: isInvited ? AppStrings.invited : AppStrings.invite,
        filled: false,
        onTap: onInvite,
      );
    }
    if (isFollowing) {
      return PillButton(
        label: AppStrings.following,
        filled: false,
        onTap: null,
      );
    }
    return PillButton(
      label: isRequested ? AppStrings.requestedButton : AppStrings.follow,
      filled: !isRequested,
      onTap: onFollow,
    );
  }
}

/// Small rounded action button (Follow / Accept / Cancel ...).
class PillButton extends StatelessWidget {
  const PillButton({
    super.key,
    required this.label,
    required this.filled,
    required this.onTap,
  });

  final String label;
  final bool filled;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: filled ? AppColors.buttonPrimary : AppColors.buttonSecondary,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          height: 36,
          constraints: const BoxConstraints(minWidth: 70),
          padding: const EdgeInsets.symmetric(horizontal: 14),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              color: filled
                  ? AppColors.buttonPrimaryText
                  : AppColors.buttonSecondaryText,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}
