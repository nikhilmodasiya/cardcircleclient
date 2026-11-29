import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/app_images.dart' show AppImages;
import '../../../app/app_strings.dart' show AppStrings;
import '../../../shared/coming_soon.dart' show ComingSoon;
import '../../auth/provider/auth_provider.dart';
import '../../dashboard/provider/dashboard_provider.dart';
import '../provider/home_provider.dart';
import '../widgets/home_setup_view.dart';

/// Home tab. New user (no cards) -> setup steps. Otherwise -> home feed.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final home = ref.watch(homeProvider);
    final user = ref.watch(authProvider.select((s) => s.user));
    final dashboard = ref.read(dashboardProvider.notifier);

    if (!home.showSetup) {
      return const ComingSoon(
        label: AppStrings.tabHome,
        iconPath: AppImages.tabHome,
      );
    }

    return HomeSetupView(
      firstName: (user?.name ?? '').trim().split(' ').first,
      initials: user?.initials ?? '?',
      photoUrl: user?.photoUrl,
      stepsDone: home.stepsDone,
      cardsDone: home.hasCards,
      circleDone: home.hasCircle,
      // TODO: open the add-card / add-people screens when they exist.
      onAddCards: () => dashboard.selectTab(DashboardTab.cards),
      onBuildCircle: () => dashboard.selectTab(DashboardTab.community),
    );
  }
}
