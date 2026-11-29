import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show TextInputFormatter;

import '../app/app_colors.dart' show AppColors;

class CustomTextField extends StatelessWidget {
  final String label;
  final String hintText;
  final String? errorText;

  /// Small grey text under the field.
  final String? helperText;

  /// Shows a grey "Optional" after the label.
  final bool optional;
  final IconData? prefixIcon;

  /// Custom leading widget (e.g. a country code). Takes priority over [prefixIcon].
  final Widget? prefix;
  final List<TextInputFormatter>? inputFormatters;
  final Widget? suffixIcon;
  final bool obscureText;
  final bool isFocused;
  final Color fillColor;
  final TextEditingController? controller;
  final String? initialValue;
  final FormFieldValidator<String>? validator;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onFieldSubmitted;
  final void Function()? onTap;
  final TextInputType? keyboardType;
  final TextCapitalization textCapitalization;
  final int maxLines;
  final bool required;
  final bool enabled;
  final bool readOnly;
  final double borderRadius;
  final EdgeInsetsGeometry? contentPadding;
  final Iterable<String>? autofillHints;

  const CustomTextField({
    super.key,
    required this.label,
    this.hintText = '',
    this.errorText,
    this.helperText,
    this.optional = false,
    this.prefixIcon,
    this.prefix,
    this.inputFormatters,
    this.suffixIcon,
    this.obscureText = false,
    this.isFocused = false,
    this.fillColor = AppColors.colorWhite,
    this.controller,
    this.initialValue,
    this.validator,
    this.onChanged,
    this.onFieldSubmitted,
    this.keyboardType,
    this.textCapitalization = TextCapitalization.none,
    this.maxLines = 1,
    this.required = true,
    this.enabled = true,
    this.readOnly = false,
    this.borderRadius = 16,
    this.contentPadding,
    this.onTap,
    this.autofillHints,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            text: required ? '* ' : '',
            style: TextStyle(
              color: AppColors.colorRed,
              fontSize: 13,
              height: 1.23,
              fontFamily: Theme.of(context).textTheme.bodyMedium?.fontFamily,
            ),
            children: [
              TextSpan(
                text: label,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                  height: 1.23, // 16px line
                ),
              ),
              if (optional)
                const TextSpan(
                  text: '  Optional',
                  style: TextStyle(
                    color: AppColors.textHint,
                    fontWeight: FontWeight.w400,
                    fontSize: 11,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          onTap: onTap,
          controller: controller,
          initialValue: initialValue,
          validator: validator,
          onChanged: onChanged,
          autofillHints: autofillHints,
          onFieldSubmitted: onFieldSubmitted,
          keyboardType: keyboardType,
          inputFormatters: inputFormatters,
          textCapitalization: textCapitalization,
          maxLines: obscureText ? 1 : maxLines,
          enabled: enabled,
          readOnly: readOnly,
          obscureText: obscureText,
          style: const TextStyle(fontSize: 16, color: AppColors.textPrimary),
          decoration: InputDecoration(
            // 24px text line + 14px top/bottom = 52px box (Figma), 14px sides.
            contentPadding:
                contentPadding ??
                const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            isDense: true,
            errorText: errorText,
            errorMaxLines: 3,
            helperText: helperText,
            helperMaxLines: 3,
            helperStyle: const TextStyle(
              color: AppColors.textHint,
              fontSize: 12,
            ),
            prefixIcon:
                prefix ??
                (prefixIcon == null
                    ? null
                    : Icon(prefixIcon, color: AppColors.textHint, size: 12)),
            hintText: hintText,
            hintStyle: const TextStyle(color: AppColors.textHint, fontSize: 16),
            prefixIconConstraints: const BoxConstraints(),
            suffixIcon: suffixIcon,
            suffixIconConstraints: const BoxConstraints(),
            filled: true,
            fillColor: fillColor,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(borderRadius),
              borderSide: const BorderSide(color: AppColors.borderColor),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(borderRadius),
              borderSide: const BorderSide(color: AppColors.borderColor),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(borderRadius),
              borderSide: const BorderSide(color: AppColors.primaryColor),
            ),
          ),
        ),
      ],
    );
  }
}
