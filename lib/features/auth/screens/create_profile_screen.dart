import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show LengthLimitingTextInputFormatter;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/app_colors.dart' show AppColors;
import '../../../app/app_constants.dart' show AppConstants;
import '../../../app/app_strings.dart' show AppStrings;
import '../../../shared/circle_back_button.dart' show CircleBackButton;
import '../../../shared/custom_button.dart' show CustomButton;
import '../../../shared/custom_text_field.dart' show CustomTextField;
import '../../../shared/status_icon.dart' show StatusIcon;
import '../../../shared/username_input_formatter.dart';
import '../provider/create_profile_provider.dart';

/// Figma "04 · Create profile".
/// No variables here: everything comes from createProfileProvider.
class CreateProfileScreen extends ConsumerWidget {
  const CreateProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(createProfileProvider);
    final notifier = ref.read(createProfileProvider.notifier);
    final enabled = !profile.isLoading;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
          child: Form(
            key: notifier.formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                CircleBackButton(onPressed: enabled ? notifier.back : null),
                const SizedBox(height: 24),
                const Text(
                  AppStrings.createProfile,
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: AppColors.colorBlack,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  AppStrings.createProfileSubtitle,
                  style: TextStyle(color: AppColors.textHint, fontSize: 14),
                ),
                const SizedBox(height: 28),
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
                const SizedBox(height: 20),
                CustomTextField(
                  label: AppStrings.username,
                  hintText: AppStrings.usernameHint,
                  helperText: AppStrings.usernameHelper,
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
                  keyboardType: TextInputType.visiblePassword, // no autocorrect
                  inputFormatters: [
                    UsernameInputFormatter(),
                    LengthLimitingTextInputFormatter(
                      AppConstants.usernameMaxLength,
                    ),
                  ],
                  prefix: const Padding(
                    padding: EdgeInsets.only(
                      left: 16,
                      // right: 4,
                      top: 16,
                      bottom: 16,
                    ),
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
                const SizedBox(height: 20),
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
                const SizedBox(height: 20),
                CustomTextField(
                  label: AppStrings.dob,
                  hintText: AppStrings.dobHint,
                  helperText: AppStrings.dobHelper,
                  required: false,
                  controller: notifier.dobController,
                  validator: notifier.validateDob,
                  enabled: enabled,
                  readOnly: true,
                  suffixIcon: const Icon(
                    Icons.calendar_today_outlined,
                    size: 18,
                    color: AppColors.textHint,
                  ),
                  onTap: () => notifier.pickDob(context),
                ),
                const SizedBox(height: 32),
                CustomButton(
                  cMargin: EdgeInsets.zero,
                  text: AppStrings.continueText,
                  trailingIcon: Icons.arrow_forward,
                  showLoader: profile.isLoading,
                  action: notifier.submit,
                ),
              ],
            ),
          ),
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

/// "Suggested: @aarav.mehta  @aaravm  @aarav_c" (scrolls sideways).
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
            const SizedBox(width: 8),
            ActionChip(
              label: Text('@$username'),
              labelStyle: const TextStyle(
                color: AppColors.primaryColor,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
              backgroundColor: AppColors.primaryColor.withAlpha(20),
              side: BorderSide.none,
              shape: const StadiumBorder(),
              visualDensity: VisualDensity.compact,
              onPressed: onSelected == null
                  ? null
                  : () => onSelected!(username),
            ),
          ],
        ],
      ),
    );
  }
}
