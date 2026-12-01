import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/app_images.dart' show AppImages;
import '../../../app/app_strings.dart' show AppStrings;
import '../../home/provider/journey_provider.dart';

/// The 4 tabs from Figma "06 · Home" tab bar.
enum DashboardTab {
  home(AppStrings.tabHome, AppImages.tabHome),
  cards(AppStrings.tabCards, AppImages.tabCard),
  community(AppStrings.tabCommunity, AppImages.tabCommunity),
  news(AppStrings.tabNews, AppImages.tabNews);

  const DashboardTab(this.label, this.iconPath);
  final String label; // tab label + screen title
  final String iconPath;
}

class DashboardState {
  const DashboardState({
    this.tab = DashboardTab.home,
    this.unreadNotifications = 0,
  });

  final DashboardTab tab; // selected tab
  final int unreadNotifications; // red badge on the bell (hidden when 0)

  DashboardState copyWith({DashboardTab? tab, int? unreadNotifications}) =>
      DashboardState(
        tab: tab ?? this.tab,
        unreadNotifications: unreadNotifications ?? this.unreadNotifications,
      );
}

class DashboardNotifier extends Notifier<DashboardState> {
  @override
  DashboardState build() => const DashboardState();

  void selectTab(DashboardTab tab) {
    final from = state.tab;
    state = state.copyWith(tab: tab);
    // Back on Home: the setup panel comes from GET /me/journey.
    if (tab == DashboardTab.home && from != DashboardTab.home) {
      ref.read(journeyProvider.notifier).load();
    }
    final feature = switch (tab) {
      DashboardTab.community => JourneyFeature.community,
      DashboardTab.news => JourneyFeature.news,
      _ => null,
    };
    if (feature != null) {
      ref.read(journeyProvider.notifier).markSeen(feature);
    }
  }

  /// Call this when the notifications API is ready.
  void setUnreadNotifications(int count) =>
      state = state.copyWith(unreadNotifications: count);
}

/// autoDispose: back to the Home tab after logout / next login.
final dashboardProvider =
    NotifierProvider.autoDispose<DashboardNotifier, DashboardState>(
      DashboardNotifier.new,
    );
