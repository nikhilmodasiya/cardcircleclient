import 'package:flutter/material.dart';

import '../app/app_colors.dart' show AppColors;

/// Small round suffix used inside text fields:
///   green ✓ = valid / available, red ✕ = invalid / taken, spinner = checking.
class StatusIcon extends StatelessWidget {
  const StatusIcon({super.key, required this.isValid, this.label})
    : isLoading = false;
  const StatusIcon.loading({super.key})
    : isValid = false,
      isLoading = true,
      label = null;

  final bool isValid;
  final bool isLoading;

  /// Optional text after the icon, e.g. "Available" / "Taken".
  final String? label;

  @override
  Widget build(BuildContext context) {
    final color = isValid ? AppColors.colorGreen : AppColors.colorRed;
    return Center(
      widthFactor: 1,
      child: Padding(
        padding: const EdgeInsets.only(right: 14),
        child: isLoading
            ? const SizedBox(
                width: 14,
                height: 14,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.textHint,
                ),
              )
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 14.6,
                    height: 14.6,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: color,
                    ),
                    child: Icon(
                      isValid ? Icons.check : Icons.close,
                      size: 10,
                      color: AppColors.colorWhite,
                    ),
                  ),
                  if (label != null) ...[
                    const SizedBox(width: 4),
                    Text(
                      label!,
                      style: TextStyle(
                        color: color,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ],
              ),
      ),
    );
  }
}
