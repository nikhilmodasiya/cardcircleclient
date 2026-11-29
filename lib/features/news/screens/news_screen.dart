import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/app_images.dart' show AppImages;
import '../../../app/app_strings.dart' show AppStrings;
import '../../../shared/coming_soon.dart' show ComingSoon;
import '../provider/news_provider.dart';

/// News tab.
class NewsScreen extends ConsumerWidget {
  const NewsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final news = ref.watch(newsProvider);

    if (news.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    return const ComingSoon(
      label: AppStrings.tabNews,
      iconPath: AppImages.tabNews,
    );
  }
}
