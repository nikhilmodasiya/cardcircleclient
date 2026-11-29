import 'package:flutter/material.dart';

import '../app/app_colors.dart' show AppColors;

/// Search box with a magnifier icon (Add cards, Build circle, Best card).
class SearchField extends StatelessWidget {
  const SearchField({
    super.key,
    required this.hint,
    this.controller,
    this.focusNode,
    this.onChanged,
    this.fillColor = AppColors.colorWhite,
    this.showBorder = true,
    this.height = 52,
    this.radius = 18,
    this.iconColor = AppColors.textHint,
    this.keyboardType,
  });

  final String hint;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final ValueChanged<String>? onChanged;
  final Color fillColor;
  final bool showBorder;
  final double height;
  final double radius;
  final Color iconColor;
  final TextInputType? keyboardType;

  @override
  Widget build(BuildContext context) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(radius),
      borderSide: showBorder
          ? const BorderSide(color: AppColors.borderColor)
          : BorderSide.none,
    );
    return SizedBox(
      height: height,
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        onChanged: onChanged,
        keyboardType: keyboardType,
        textInputAction: TextInputAction.search,
        style: const TextStyle(fontSize: 16, color: AppColors.textPrimary),
        decoration: InputDecoration(
          hintText: hint,
          hintMaxLines: 1,
          hintStyle: const TextStyle(color: AppColors.textHint, fontSize: 16),
          prefixIcon: Icon(Icons.search_rounded, size: 22, color: iconColor),
          prefixIconConstraints: const BoxConstraints(minWidth: 46),
          contentPadding: EdgeInsets.zero,
          filled: true,
          fillColor: fillColor,
          border: border,
          enabledBorder: border,
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(radius),
            borderSide: const BorderSide(color: AppColors.primaryColor),
          ),
        ),
      ),
    );
  }
}
