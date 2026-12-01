import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../auth/provider/auth_provider.dart';
import '../../auth/provider/profile_photo_provider.dart';
import '../../cards/screens/cards_screen.dart';
import '../../community/screens/community_screen.dart';
import '../../home/screens/home_screen.dart';
import '../../news/screens/news_screen.dart';
import '../provider/dashboard_provider.dart';
import '../widgets/dashboard_app_bar.dart';
import '../widgets/dashboard_bottom_bar.dart';

/// Dashboard shell: header + floating bottom tab bar (Figma "06 · Home").
/// Each tab is its own screen + provider (home, cards, community, news).
/// No variables here: values come from dashboardProvider / authProvider.
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboard = ref.watch(dashboardProvider);
    final dashboardNotifier = ref.read(dashboardProvider.notifier);
    final user = ref.watch(authProvider.select((s) => s.user));
    final photo = ref.watch(profilePhotoProvider);

    return Scaffold(
      extendBody: true, // content scrolls behind the floating tab bar
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            DashboardAppBar(
              title: dashboard.tab.label,
              initials: user?.initials ?? '?',
              photoUrl: user?.photoUrl,
              localPhotoPath: photo.localPath,
              isPhotoLoading: photo.isLoading,
              unreadNotifications: dashboard.unreadNotifications,
              onBellTap: () {}, // notifications screen comes later
              onAvatarTap: () => context.push('/profile'),
              onAddTap: dashboard.tab == DashboardTab.cards
                  ? () => context.push('/add-cards')
                  : null,
            ),
            Expanded(
              // IndexedStack keeps each tab's scroll position.
              child: IndexedStack(
                index: dashboard.tab.index,
                // Same order as DashboardTab.
                children: const [
                  HomeScreen(),
                  CardsScreen(),
                  CommunityScreen(),
                  NewsScreen(),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: DashboardBottomBar(
        selected: dashboard.tab,
        onSelected: dashboardNotifier.selectTab,
      ),
    );
  }
}
