import 'dart:io' show File;

import 'package:flutter/material.dart';

import '../app/app_colors.dart' show AppColors;
import 'app_network_image.dart';

/// User photo with 3 states:
/// 1. [localPath] -> the image just picked (shown while it uploads)
/// 2. [photoUrl]  -> the uploaded photo (cached)
/// 3. neither     -> [placeholder] (e.g. initials or "Add photo")
/// [isLoading] draws a spinner on top (uploading / removing).
class ProfilePhoto extends StatelessWidget {
  const ProfilePhoto({
    super.key,
    required this.size,
    required this.placeholder,
    this.photoUrl,
    this.localPath,
    this.isLoading = false,
    this.borderRadius, // null = circle
  });

  final double size;
  final Widget placeholder;
  final String? photoUrl;
  final String? localPath;
  final bool isLoading;
  final double? borderRadius;

  bool get _isCircle => borderRadius == null;

  @override
  Widget build(BuildContext context) {
    final Widget image;
    if (localPath != null) {
      image = Image.file(
        File(localPath!),
        width: size,
        height: size,
        fit: BoxFit.cover,
        cacheWidth: (size * MediaQuery.devicePixelRatioOf(context)).round(),
      );
    } else if (photoUrl != null && photoUrl!.isNotEmpty) {
      image = AppNetworkImage(
        url: photoUrl,
        width: size,
        height: size,
        // Broken / unreachable URL -> show the placeholder, not an error icon.
        errorWidget: placeholder,
      );
    } else {
      return SizedBox.square(dimension: size, child: placeholder);
    }

    return SizedBox.square(
      dimension: size,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(
          _isCircle ? size / 2 : borderRadius!,
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            image,
            if (isLoading)
              ColoredBox(
                color: AppColors.colorBlack.withAlpha(90),
                child: const Center(
                  child: SizedBox.square(
                    dimension: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: AppColors.colorWhite,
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
