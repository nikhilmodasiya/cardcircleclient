import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/app_images.dart' show AppImages;
import '../../../app/app_strings.dart' show AppStrings;
import '../../../shared/coming_soon.dart' show ComingSoon;
import '../provider/community_provider.dart';

/// Community tab.
class CommunityScreen extends ConsumerWidget {
  const CommunityScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final community = ref.watch(communityProvider);

    if (community.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    return const ComingSoon(
      label: AppStrings.tabCommunity,
      iconPath: AppImages.tabCommunity,
    );
  }
}
