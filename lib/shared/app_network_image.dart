import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app/app_colors.dart' show AppColors;
import '../core/network/auth_image_cache.dart';

/// Network image with disk + memory cache (cached_network_image).
/// Use it for every remote image in the app.
/// URLs on our API (e.g. user.photoUrl) are fetched WITH the access token
/// via [authImageCacheProvider]; other URLs are loaded normally.
///
///   AppNetworkImage(url: user.photoUrl, width: 40, height: 40, isCircle: true)
class AppNetworkImage extends ConsumerWidget {
  const AppNetworkImage({
    super.key,
    required this.url,
    required this.width,
    required this.height,
    this.fit = BoxFit.cover,
    this.isCircle = false,
    this.borderRadius = 0,
    this.placeholder,
    this.errorWidget,
  });

  final String? url;
  final double width;
  final double height;
  final BoxFit fit;
  final bool isCircle;
  final double borderRadius;

  /// Shown while loading. Default: grey box with a small spinner.
  final Widget? placeholder;

  /// Shown when [url] is empty or fails to load. Default: grey box + icon.
  final Widget? errorWidget;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasUrl = url != null && url!.trim().isNotEmpty;
    // Decode at display size (not full size) to save memory.
    final dpr = MediaQuery.devicePixelRatioOf(context);

    final image = hasUrl
        ? CachedNetworkImage(
            imageUrl: url!,
            cacheManager: isApiUrl(url!)
                ? ref.read(authImageCacheProvider)
                : null, // null = default public cache
            width: width,
            height: height,
            fit: fit,
            memCacheWidth: (width * dpr).round(),
            fadeInDuration: const Duration(milliseconds: 200),
            placeholder: (_, _) => placeholder ?? _box(loading: true),
            errorWidget: (_, _, _) => errorWidget ?? _box(),
          )
        : errorWidget ?? _box();

    if (isCircle) return ClipOval(child: image);
    if (borderRadius > 0) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: image,
      );
    }
    return image;
  }

  Widget _box({bool loading = false}) => Container(
    width: width,
    height: height,
    color: AppColors.dividerColor,
    alignment: Alignment.center,
    child: loading
        ? const SizedBox.square(
            dimension: 16,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: AppColors.textHint,
            ),
          )
        : Icon(
            Icons.image_not_supported_outlined,
            size: width / 3,
            color: AppColors.textHint,
          ),
  );
}
