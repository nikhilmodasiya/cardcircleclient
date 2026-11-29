import 'package:flutter/material.dart';

import '../../app/app_colors.dart' show AppColors;

/// Attached to MaterialApp in main.dart so snackbars can be shown
/// from anywhere (providers too) without a BuildContext.
final GlobalKey<ScaffoldMessengerState> scaffoldMessengerKey =
    GlobalKey<ScaffoldMessengerState>();

class MessageUtils {
  void showSuccessMessage(String message) {
    showSnackbar(message, backgroundColor: AppColors.primaryColor);
  }

  void showErrorMessage(String message) {
    showSnackbar(message, backgroundColor: AppColors.colorRed.withAlpha(200));
  }

  void showSnackbar(
    String message, {
    Color? backgroundColor,
    SnackBarBehavior behavior = SnackBarBehavior.floating,
  }) {
    scaffoldMessengerKey.currentState
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          elevation: 4.0,
          content: Text(message),
          backgroundColor: backgroundColor ?? AppColors.colorBlack,
          behavior: behavior,
          showCloseIcon: true,
          duration: const Duration(seconds: 3),
        ),
      );
  }
}
