import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app/app_colors.dart' show AppColors;
import '../app/app_constants.dart' show AppConstants;
import '../app/app_strings.dart' show AppStrings;
import 'custom_text_field.dart';
import 'status_icon.dart';

/// India-only mobile input: fixed "+91" prefix, digits only, max 10 digits.
/// Shows a green dot when valid and a red dot otherwise (once [showStatus]).
class MobileNumberField extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final bool isValid;
  final bool showStatus;
  final bool enabled;

  const MobileNumberField({
    super.key,
    required this.controller,
    required this.isValid,
    required this.showStatus,
    this.onChanged,
    this.onSubmitted,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return CustomTextField(
      label: AppStrings.mobileNumber,
      hintText: AppStrings.mobileNumberHint,
      required: false,
      controller: controller,
      enabled: enabled,
      onChanged: onChanged,
      onFieldSubmitted: onSubmitted,
      keyboardType: TextInputType.phone,
      autofillHints: const [AutofillHints.telephoneNumberNational],
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(AppConstants.mobileNumberLength),
      ],
      prefix: const _DialCodePrefix(),
      contentPadding: const EdgeInsets.fromLTRB(10, 14, 14, 14),
      suffixIcon: showStatus ? StatusIcon(isValid: isValid) : null,
    );
  }
}

class _DialCodePrefix extends StatelessWidget {
  const _DialCodePrefix();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 14),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            AppConstants.indiaDialCode,
            style: TextStyle(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w600,
              fontSize: 16,
            ),
          ),
          const SizedBox(width: 8),
          Container(width: 1, height: 22, color: AppColors.dividerColor),
        ],
      ),
    );
  }
}
