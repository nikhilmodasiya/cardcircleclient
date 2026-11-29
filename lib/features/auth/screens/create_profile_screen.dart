import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show LengthLimitingTextInputFormatter;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/app_colors.dart' show AppColors;
import '../../../app/app_constants.dart' show AppConstants;
import '../../../app/app_dimens.dart' show AppDimens;
import '../../../app/app_strings.dart' show AppStrings;
import '../../../shared/circle_back_button.dart' show CircleBackButton;
import '../../../shared/custom_button.dart' show CustomButton;
import '../../../shared/custom_text_field.dart' show CustomTextField;
import '../../../shared/status_icon.dart' show StatusIcon;
import '../../../shared/username_input_formatter.dart';
import '../../../shared/profile_photo.dart' show ProfilePhoto;
import '../provider/auth_provider.dart';
import '../provider/create_profile_provider.dart';
import '../provider/profile_photo_provider.dart';

/// Figma "04 · Create profile".
/// No variables here: everything comes from createProfileProvider.
class CreateProfileScreen extends ConsumerWidget {
  const CreateProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(createProfileProvider);
    final notifier = ref.read(createProfileProvider.notifier);
    final enabled = !profile.isLoading;
    final photo = ref.watch(profilePhotoProvider);
    final photoUrl = ref.watch(authProvider.select((s) => s.user?.photoUrl));

    // System back (Android gesture / button) asks first, like the back arrow.
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && enabled) _confirmBack(context, notifier);
      },
      child: Scaffold(
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AppDimens.screenPadding,
              9, // back button at y=56
              AppDimens.screenPadding,
              24,
            ),
            child: Form(
              key: notifier.formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  CircleBackButton(
                    onPressed: enabled
                        ? () => _confirmBack(context, notifier)
                        : null,
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    AppStrings.createProfile,
                    style: TextStyle(
                      fontSize: 30,
                      height: 1.2,
                      fontWeight: FontWeight.bold,
                      color: AppColors.colorBlack,
                    ),
                  ),
                  const SizedBox(height: 11),
                  const Text(
                    AppStrings.createProfileSubtitle,
                    style: TextStyle(
                      color: AppColors.textHint,
                      fontSize: 14,
                      height: 1.2, // 17px line
                    ),
                  ),
                  const SizedBox(height: 29),
                  _AddPhoto(
                    photoUrl: photoUrl,
                    photo: photo,
                    onTap: enabled ? () => _onPhotoTap(context, ref) : null,
                  ),
                  const SizedBox(height: 18),
                  CustomTextField(
                    label: AppStrings.fullName,
                    hintText: AppStrings.fullNameHint,
                    required: false,
                    controller: notifier.nameController,
                    validator: notifier.validateName,
                    enabled: enabled,
                    textCapitalization: TextCapitalization.words,
                    autofillHints: const [AutofillHints.name],
                  ),
                  const SizedBox(height: AppDimens.fieldGap),
                  CustomTextField(
                    label: AppStrings.username,
                    hintText: AppStrings.usernameHint,
                    required: false,
                    controller: notifier.usernameController,
                    validator: notifier.validateUsername,
                    onChanged: notifier.onUsernameChanged, // debounced check
                    // Live "This username is taken" (red, replaces helper text).
                    errorText: profile.usernameStatus == UsernameStatus.taken
                        ? profile.usernameError
                        : null,
                    suffixIcon: _usernameSuffix(profile.usernameStatus),
                    enabled: enabled,
                    autofillHints: const [AutofillHints.newUsername],
                    // Lowercase letters, numbers, . and _ only, max 30.
                    keyboardType:
                        TextInputType.visiblePassword, // no autocorrect
                    inputFormatters: [
                      UsernameInputFormatter(),
                      LengthLimitingTextInputFormatter(
                        AppConstants.usernameMaxLength,
                      ),
                    ],
                    // "@" 14px from the edge, text 4px after it.
                    contentPadding: const EdgeInsets.fromLTRB(4, 14, 0, 14),
                    prefix: const Padding(
                      padding: EdgeInsets.only(left: 14),
                      child: Text(
                        '@',
                        style: TextStyle(
                          color: AppColors.textHint,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  if (profile.suggestions.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    _UsernameSuggestions(
                      suggestions: profile.suggestions,
                      onSelected: enabled ? notifier.selectSuggestion : null,
                    ),
                  ],
                  const SizedBox(height: 8),
                  const Text(
                    AppStrings.usernameHelper,
                    style: TextStyle(color: AppColors.textHint, fontSize: 12),
                  ),
                  const SizedBox(height: AppDimens.fieldGap),
                  CustomTextField(
                    label: AppStrings.email,
                    hintText: AppStrings.emailHint,
                    required: false,
                    optional: true,
                    controller: notifier.emailController,
                    validator: notifier.validateEmail,
                    enabled: enabled,
                    keyboardType: TextInputType.emailAddress,
                    autofillHints: const [AutofillHints.email],
                  ),
                  const SizedBox(height: AppDimens.fieldGap),
                  CustomTextField(
                    label: AppStrings.dob,
                    hintText: AppStrings.dobHint,
                    helperText: AppStrings.dobHelper,
                    required: false,
                    controller: notifier.dobController,
                    validator: notifier.validateDob,
                    enabled: enabled,
                    readOnly: true,
                    suffixIcon: const Padding(
                      padding: EdgeInsets.only(right: 14),
                      child: Icon(
                        Icons.calendar_today_outlined,
                        size: 18,
                        color: AppColors.textHint,
                      ),
                    ),
                    onTap: () => notifier.pickDob(context),
                  ),
                ],
              ),
            ),
          ),
        ),
        // Continue sticks to the bottom; the form scrolls above it.
        bottomNavigationBar: SafeArea(
          minimum: const EdgeInsets.fromLTRB(
            AppDimens.screenPadding,
            12,
            AppDimens.screenPadding,
            16,
          ),
          child: CustomButton(
            cMargin: EdgeInsets.zero,
            text: AppStrings.continueText,
            trailingIcon: Icons.arrow_forward,
            showLoader: profile.isLoading,
            action: notifier.submit,
          ),
        ),
      ),
    );
  }

  /// Going back logs the user out, so ask first.
  Future<void> _confirmBack(
    BuildContext context,
    CreateProfileNotifier notifier,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text(AppStrings.leaveProfileTitle),
        content: const Text(AppStrings.leaveProfileBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text(AppStrings.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text(
              AppStrings.logout,
              style: TextStyle(color: AppColors.colorRed),
            ),
          ),
        ],
      ),
    );
    if (confirmed == true) notifier.back();
  }

  /// No photo -> open the gallery. Has photo -> choose again or remove.
  void _onPhotoTap(BuildContext context, WidgetRef ref) {
    final photoNotifier = ref.read(profilePhotoProvider.notifier);
    final hasPhoto = ref.read(authProvider).user?.photoUrl != null;
    if (!hasPhoto) {
      photoNotifier.pickFromGallery();
      return;
    }
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text(AppStrings.changePhoto),
              onTap: () {
                Navigator.pop(sheetContext);
                photoNotifier.pickFromGallery();
              },
            ),
            ListTile(
              leading: const Icon(
                Icons.delete_outline,
                color: AppColors.colorRed,
              ),
              title: const Text(
                AppStrings.removePhoto,
                style: TextStyle(color: AppColors.colorRed),
              ),
              onTap: () {
                Navigator.pop(sheetContext);
                photoNotifier.removePhoto();
              },
            ),
          ],
        ),
      ),
    );
  }

  /// Same green ✓ / red ✕ suffix as the mobile number field.
  Widget? _usernameSuffix(UsernameStatus status) {
    switch (status) {
      case UsernameStatus.idle:
        return null;
      case UsernameStatus.checking:
        return const StatusIcon.loading();
      case UsernameStatus.available:
        return const StatusIcon(isValid: true, label: AppStrings.available);
      case UsernameStatus.taken:
        return const StatusIcon(isValid: false, label: AppStrings.taken);
    }
  }
}

/// "Add photo" tile: 100px rounded square, 32px badge, "Optional" below.
/// Shows the picked / uploaded photo when there is one.
class _AddPhoto extends StatelessWidget {
  const _AddPhoto({required this.photo, this.photoUrl, this.onTap});

  final ProfilePhotoState photo;
  final String? photoUrl;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final hasPhoto = photo.localPath != null || photoUrl != null;
    return Column(
      children: [
        GestureDetector(
          onTap: photo.isLoading ? null : onTap,
          child: SizedBox.square(
            dimension: 104, // 100 tile + 4 for the badge sticking out
            child: Stack(
              children: [
                ProfilePhoto(
                  size: 100,
                  borderRadius: 28,
                  photoUrl: photoUrl,
                  localPath: photo.localPath,
                  isLoading: photo.isLoading,
                  placeholder: const _EmptyPhoto(),
                ),
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: AppColors.primaryColor,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.backgroundColor,
                        width: 2,
                      ),
                    ),
                    child: Icon(
                      hasPhoto ? Icons.edit_outlined : Icons.add,
                      color: AppColors.colorWhite,
                      size: hasPhoto ? 15 : 18,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          AppStrings.optional,
          style: TextStyle(color: AppColors.textHint, fontSize: 11),
        ),
      ],
    );
  }
}

/// Empty tile: image icon + "Add photo".
class _EmptyPhoto extends StatelessWidget {
  const _EmptyPhoto();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.colorWhite,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: AppColors.borderColor),
      ),
      child: const Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.add_photo_alternate_outlined,
            color: AppColors.textHint,
            size: 22,
          ),
          SizedBox(height: 6),
          Text(
            AppStrings.addPhoto,
            style: TextStyle(
              color: AppColors.textHint,
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

/// "Suggested  @aarav.mehta  @aaravm  @aarav_c" — 30px pills, scrolls sideways.
class _UsernameSuggestions extends StatelessWidget {
  const _UsernameSuggestions({required this.suggestions, this.onSelected});

  final List<String> suggestions;
  final ValueChanged<String>? onSelected;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          const Text(
            AppStrings.suggested,
            style: TextStyle(color: AppColors.textHint, fontSize: 12),
          ),
          for (final username in suggestions) ...[
            const SizedBox(width: 7),
            Material(
              color: AppColors.primaryColor.withAlpha(20),
              shape: const StadiumBorder(),
              child: InkWell(
                customBorder: const StadiumBorder(),
                onTap: onSelected == null ? null : () => onSelected!(username),
                child: Container(
                  height: 30,
                  padding: const EdgeInsets.symmetric(horizontal: 11),
                  alignment: Alignment.center,
                  child: Text(
                    '@$username',
                    style: const TextStyle(
                      color: AppColors.primaryColor,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
