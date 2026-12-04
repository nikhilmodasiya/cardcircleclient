import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/app_colors.dart' show AppColors;
import '../../../app/app_dimens.dart' show AppDimens;
import '../../../app/app_strings.dart' show AppStrings;
import '../../../shared/circle_back_button.dart' show CircleBackButton;
import '../../../shared/confirm_dialog.dart' show showConfirmDialog;
import '../../../shared/initials_avatar.dart' show InitialsAvatar;
import '../../../shared/profile_photo.dart' show ProfilePhoto;
import '../../auth/models/user_model.dart';
import '../../auth/provider/auth_provider.dart';
import '../../auth/provider/profile_photo_provider.dart';
import '../../circle/domain/repo/invite_repo.dart';
import '../../circle/provider/invite_actions.dart';
import '../../config/provider/config_provider.dart';
import '../../../core/utils/message_utils.dart' show MessageUtils;

/// Figma "15 · Profile". Opened from the avatar in the dashboard header.
/// No variables here: values come from authProvider / profilePhotoProvider.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider.select((s) => s.user));
    final photo = ref.watch(profilePhotoProvider);
    final config = ref.read(configProvider.notifier);

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppDimens.screenPadding,
            8,
            AppDimens.screenPadding,
            24,
          ),
          children: [
            _Header(
              onBack: () => context.pop(),
              onShare: () {}, // TODO: share profile link (needs share_plus)
            ),
            const SizedBox(height: 16),
            _UserHeader(
              user: user,
              photo: photo,
              onEdit: () => _showEditSheet(context, ref),
            ),
            const SizedBox(height: 16),
            _StatsCard(
              following: user?.followingCount ?? 0,
              followers: user?.followersCount ?? 0,
              requests: user?.followRequestsCount ?? 0,
              onFollowingTap: () => context.push('/your-people?tab=following'),
              onFollowersTap: () => context.push('/your-people'),
            ),
            const SizedBox(height: 16),
            _MenuCard(
              items: [
                _MenuItem(
                  icon: Icons.notifications,
                  label: AppStrings.notificationPreferences,
                  onTap: () {},
                ),
                _MenuItem(
                  icon: Icons.lock,
                  label: AppStrings.privacyAndVisibility,
                  onTap: () {},
                ),
                _MenuItem(
                  icon: Icons.block,
                  label: AppStrings.blockedPeople,
                  onTap: () => context.push('/blocked'),
                ),
                _MenuItem(
                  icon: Icons.person_add_alt_1,
                  label: AppStrings.inviteFriends,
                  onTap: () => _invite(ref),
                ),
                _MenuItem(
                  icon: Icons.balance,
                  label: AppStrings.termsAndConditions,
                  onTap: config.openTerms,
                ),
                _MenuItem(
                  icon: Icons.shield,
                  label: AppStrings.privacyPolicy,
                  onTap: config.openPrivacy,
                ),
                _MenuItem(
                  icon: Icons.delete_outline,
                  label: AppStrings.deleteAccount,
                  isDestructive: true,
                  showChevron: false,
                  onTap: () => _confirmDelete(context, ref),
                ),
                _MenuItem(
                  icon: Icons.logout,
                  label: AppStrings.logout,
                  isDestructive: true,
                  showChevron: false,
                  onTap: () => _confirmLogout(context, ref),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// "Edit" -> change / remove photo (full edit profile screen comes later).
  void _showEditSheet(BuildContext context, WidgetRef ref) {
    if (ref.read(profilePhotoProvider).isLoading) return; // upload running
    final photoNotifier = ref.read(profilePhotoProvider.notifier);
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.transparent, // sheet draws its own card
      builder: (sheetContext) => _PhotoOptionsSheet(
        hasPhoto: ref.read(authProvider).user?.photoUrl != null,
        onChange: () {
          Navigator.pop(sheetContext);
          photoNotifier.pickFromGallery();
        },
        onRemove: () {
          Navigator.pop(sheetContext);
          photoNotifier.removePhoto();
        },
        onCancel: () => Navigator.pop(sheetContext),
      ),
    );
  }

  /// Asks first: deleting is scheduled server-side and logs the user out.
  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final authNotifier = ref.read(authProvider.notifier);
    final confirmed = await showConfirmDialog(
      context,
      icon: Icons.delete_outline,
      title: AppStrings.deleteAccountTitle,
      message: AppStrings.deleteAccountBody,
      confirmLabel: AppStrings.delete,
    );
    if (confirmed) authNotifier.deleteAccount();
  }

  Future<void> _confirmLogout(BuildContext context, WidgetRef ref) async {
    final authNotifier = ref.read(authProvider.notifier);
    final confirmed = await showConfirmDialog(
      context,
      icon: Icons.logout,
      title: AppStrings.logoutTitle,
      message: AppStrings.logoutBody,
      confirmLabel: AppStrings.logout,
    );
    if (confirmed) authNotifier.logout();
  }
}

/// Back button, centered "Profile" title, share button.
class _Header extends StatelessWidget {
  const _Header({required this.onBack, required this.onShare});

  final VoidCallback onBack;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        CircleBackButton(onPressed: onBack),
        const Expanded(
          child: Text(
            AppStrings.profile,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.textHeading,
            ),
          ),
        ),
        _CircleIconButton(icon: Icons.ios_share, onTap: onShare),
      ],
    );
  }
}

/// 42px white circle with a thin border (same look as CircleBackButton).
class _CircleIconButton extends StatelessWidget {
  const _CircleIconButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      shape: const CircleBorder(side: BorderSide(color: AppColors.borderColor)),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox.square(
          dimension: AppDimens.backButtonSize,
          child: Icon(icon, size: 20, color: AppColors.textPrimary),
        ),
      ),
    );
  }
}

/// Avatar (with white ring), name, @username and the "Edit" pill.
class _UserHeader extends StatelessWidget {
  const _UserHeader({
    required this.user,
    required this.photo,
    required this.onEdit,
  });

  final UserModel? user;
  final ProfilePhotoState photo;
  final VoidCallback onEdit;

  static const double _avatar = 84;

  @override
  Widget build(BuildContext context) {
    final username = user?.username;
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(3), // white ring
          decoration: BoxDecoration(
            color: AppColors.surface,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: AppColors.shadow.withAlpha(20),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: ProfilePhoto(
            size: _avatar,
            photoUrl: user?.photoUrl, // loaded with the token (API URL)
            localPath: photo.localPath,
            isLoading: photo.isLoading,
            placeholder: InitialsAvatar(
              initials: user?.initials ?? '?',
              size: _avatar,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                user?.name ?? '',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 24,
                  height: 1.2,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textHeading,
                ),
              ),
              if (username != null && username.isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(
                  '@$username',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.textHint,
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(width: 8),
        Material(
          color: AppColors.surface,
          shape: const StadiumBorder(
            side: BorderSide(color: AppColors.borderColor),
          ),
          child: InkWell(
            customBorder: const StadiumBorder(),
            onTap: onEdit,
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.edit_outlined,
                    size: 15,
                    color: AppColors.textPrimary,
                  ),
                  SizedBox(width: 6),
                  Text(
                    AppStrings.edit,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// White rounded card used for the stats and the menu.
class _Card extends StatelessWidget {
  const _Card({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      clipBehavior: Clip.antiAlias, // ripples stay inside the corners
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: const BorderSide(color: AppColors.borderColor),
      ),
      child: child,
    );
  }
}

/// "173 Following | 248 Followers · 2 requests"
class _StatsCard extends StatelessWidget {
  const _StatsCard({
    required this.following,
    required this.followers,
    required this.requests,
    required this.onFollowingTap,
    required this.onFollowersTap,
  });

  final int following;
  final int followers;
  final int requests;
  final VoidCallback onFollowingTap;
  final VoidCallback onFollowersTap;

  static const _labelStyle = TextStyle(fontSize: 12, color: AppColors.textHint);

  @override
  Widget build(BuildContext context) {
    return _Card(
      child: IntrinsicHeight(
        child: Row(
          children: [
            Expanded(
              child: _Stat(
                value: following,
                label: const Text(AppStrings.following, style: _labelStyle),
                onTap: onFollowingTap,
              ),
            ),
            const VerticalDivider(
              width: 1,
              thickness: 1,
              color: AppColors.dividerColor,
            ),
            Expanded(
              child: _Stat(
                value: followers,
                onTap: onFollowersTap,
                label: Text.rich(
                  TextSpan(
                    text: AppStrings.followers,
                    children: [
                      if (requests > 0)
                        TextSpan(
                          text: ' · ',
                          children: [
                            TextSpan(
                              text:
                                  '$requests ${requests == 1 ? AppStrings.request : AppStrings.requests}',
                              style: const TextStyle(
                                color: AppColors.primaryColor,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                  style: _labelStyle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label, required this.onTap});

  final int value;
  final Widget label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        child: Column(
          children: [
            Text(
              '$value',
              style: const TextStyle(
                fontSize: 22,
                height: 1.2,
                fontWeight: FontWeight.w800,
                color: AppColors.textHeading,
              ),
            ),
            const SizedBox(height: 4),
            label,
          ],
        ),
      ),
    );
  }
}

class _MenuItem {
  const _MenuItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.isDestructive = false,
    this.showChevron = true,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isDestructive; // red label (Log out)
  final bool showChevron;
}

/// Settings list: grey icon tile, label, chevron, dividers between rows
/// (indented to start at the label, like the design).
class _MenuCard extends StatelessWidget {
  const _MenuCard({required this.items});
  final List<_MenuItem> items;

  static const double _hPad = 14;
  static const double _iconBox = 32;
  static const double _gap = 14;

  @override
  Widget build(BuildContext context) {
    return _Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Column(
          children: [
            for (var i = 0; i < items.length; i++) ...[
              if (i > 0)
                const Divider(
                  height: 1,
                  thickness: 1,
                  indent: _hPad + _iconBox + _gap,
                  endIndent: _hPad,
                  color: AppColors.dividerColor,
                ),
              _row(items[i]),
            ],
          ],
        ),
      ),
    );
  }

  Widget _row(_MenuItem item) {
    final color = item.isDestructive ? AppColors.error : AppColors.textPrimary;
    return InkWell(
      onTap: item.onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: _hPad, vertical: 14),
        child: Row(
          children: [
            Container(
              width: _iconBox,
              height: _iconBox,
              decoration: BoxDecoration(
                color: AppColors.backgroundColor,
                borderRadius: BorderRadius.circular(9),
              ),
              child: Icon(item.icon, size: 17, color: AppColors.textPrimary),
            ),
            const SizedBox(width: _gap),
            Expanded(
              child: Text(
                item.label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: color,
                ),
              ),
            ),
            if (item.showChevron)
              const Icon(
                Icons.chevron_right,
                size: 20,
                color: AppColors.textHint,
              ),
          ],
        ),
      ),
    );
  }
}

/// Floating action sheet: white card with title + options, Cancel pill below.
class _PhotoOptionsSheet extends StatelessWidget {
  const _PhotoOptionsSheet({
    required this.hasPhoto,
    required this.onChange,
    required this.onRemove,
    required this.onCancel,
  });

  final bool hasPhoto;
  final VoidCallback onChange;
  final VoidCallback onRemove;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(28),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 36,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.borderColor,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    AppStrings.profilePhoto,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textHeading,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    AppStrings.createProfileSubtitle, // "This is what your circle sees."
                    style: TextStyle(fontSize: 13, color: AppColors.textHint),
                  ),
                  const SizedBox(height: 16),
                  _SheetOption(
                    icon: Icons.photo_library_outlined,
                    label: AppStrings.changeProfilePhoto,
                    subtitle: AppStrings.changePhoto, // "Choose from gallery"
                    onTap: onChange,
                  ),
                  if (hasPhoto) ...[
                    const SizedBox(height: 8),
                    _SheetOption(
                      icon: Icons.hide_image_outlined,
                      label: AppStrings.removePhoto,
                      isDestructive: true,
                      onTap: onRemove,
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 10),
            Material(
              color: AppColors.surface,
              shape: const StadiumBorder(),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onCancel,
                child: const SizedBox(
                  height: AppDimens.buttonHeight,
                  child: Center(
                    child: Text(
                      AppStrings.cancel,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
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

/// One option row in [_PhotoOptionsSheet]: tinted icon tile + label.
class _SheetOption extends StatelessWidget {
  const _SheetOption({
    required this.icon,
    required this.label,
    required this.onTap,
    this.subtitle,
    this.isDestructive = false,
  });

  final IconData icon;
  final String label;
  final String? subtitle;
  final VoidCallback onTap;
  final bool isDestructive;

  @override
  Widget build(BuildContext context) {
    final accent = isDestructive ? AppColors.error : AppColors.primaryColor;
    return Material(
      color: AppColors.backgroundColor,
      clipBehavior: Clip.antiAlias,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: accent.withAlpha(26), // ~10% tint
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, size: 20, color: accent),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: isDestructive
                            ? AppColors.error
                            : AppColors.textPrimary,
                      ),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle!,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textHint,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (!isDestructive)
                const Icon(
                  Icons.chevron_right,
                  size: 20,
                  color: AppColors.textHint,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "Invite friends": WhatsApp with the user's invite (GET /me/invite).
Future<void> _invite(WidgetRef ref) async {
  final error = await sendInviteOnWhatsApp(ref.read(inviteRepoProvider));
  if (error != null) MessageUtils().showErrorMessage(error);
}
