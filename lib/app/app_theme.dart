import 'package:flutter/material.dart';

import 'app_colors.dart' show AppColors;

/// App theme built only from [AppColors], so Material widgets that we don't
/// colour by hand (spinners, chips, dialogs, sheets, snackbars, text cursor,
/// switches...) follow the same colours. Change colours in app_colors.dart,
/// not here.
class AppTheme {
  static ThemeData get light {
    final scheme =
        ColorScheme.fromSeed(
          seedColor: AppColors.primaryColor,
          surface: AppColors.surface,
        ).copyWith(
          // fromSeed shifts the seed; pin the exact brand colours.
          primary: AppColors.primaryColor,
          onPrimary: AppColors.onColor,
          primaryContainer: AppColors.primaryTint,
          onPrimaryContainer: AppColors.primaryColor,
          secondary: AppColors.primaryColor,
          onSecondary: AppColors.onColor,
          error: AppColors.error,
          onError: AppColors.onColor,
          surface: AppColors.surface,
          onSurface: AppColors.textPrimary,
          onSurfaceVariant: AppColors.textHint,
          outline: AppColors.borderColor,
          outlineVariant: AppColors.dividerColor,
          shadow: AppColors.shadow,
          scrim: AppColors.scrim,
        );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.backgroundColor,
      dividerColor: AppColors.dividerColor,
      dividerTheme: const DividerThemeData(color: AppColors.dividerColor),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.primaryColor,
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: AppColors.primaryColor,
        selectionColor: AppColors.primaryColor.withAlpha(60),
        selectionHandleColor: AppColors.primaryColor,
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: AppColors.textLink),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.buttonPrimary,
          foregroundColor: AppColors.buttonPrimaryText,
          disabledBackgroundColor: AppColors.buttonDisabled,
          disabledForegroundColor: AppColors.buttonDisabledText,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.buttonPrimary,
          foregroundColor: AppColors.buttonPrimaryText,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.textPrimary,
          side: const BorderSide(color: AppColors.borderColor),
        ),
      ),
      iconTheme: const IconThemeData(color: AppColors.textPrimary),
      chipTheme: const ChipThemeData(
        backgroundColor: AppColors.surface,
        selectedColor: AppColors.primaryColor,
        side: BorderSide(color: AppColors.borderColor),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.backgroundColor,
        surfaceTintColor: AppColors.transparent,
        dragHandleColor: AppColors.borderColor,
      ),
      dialogTheme: const DialogThemeData(
        backgroundColor: AppColors.surface,
        surfaceTintColor: AppColors.transparent,
      ),
      snackBarTheme: const SnackBarThemeData(
        backgroundColor: AppColors.snackbar,
        contentTextStyle: TextStyle(color: AppColors.onColor),
        closeIconColor: AppColors.onColor,
      ),
      inputDecorationTheme: const InputDecorationTheme(
        hintStyle: TextStyle(color: AppColors.textHint),
        focusedBorder: OutlineInputBorder(
          borderSide: BorderSide(color: AppColors.primaryColor),
        ),
      ),
    );
  }
}
