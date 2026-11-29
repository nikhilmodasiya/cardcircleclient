import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/app_images.dart' show AppImages;
import '../../../app/app_strings.dart' show AppStrings;
import '../../../shared/coming_soon.dart' show ComingSoon;
import '../provider/cards_provider.dart';

/// Cards tab.
class CardsScreen extends ConsumerWidget {
  const CardsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cards = ref.watch(cardsProvider);

    if (cards.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    return const ComingSoon(
      label: AppStrings.tabCards,
      iconPath: AppImages.tabCard,
    );
  }
}
