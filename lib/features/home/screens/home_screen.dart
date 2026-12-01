import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/app_dimens.dart' show AppDimens;
import '../../auth/provider/auth_provider.dart';
import '../../circle/provider/circle_provider.dart';
import '../../dashboard/provider/dashboard_provider.dart';
import '../provider/home_provider.dart';
import '../provider/journey_provider.dart';
import '../widgets/all_set_banner.dart';
import '../widgets/best_card_section.dart';
import '../widgets/home_setup_view.dart';
import '../widgets/your_circle_card.dart';

/// Home tab.
/// - Setup not finished -> welcome card + 2 steps (+ best card once a card
///   is added).
/// - Both steps done -> "You're all set" (until closed), "Your circle",
///   "Best card for the bill".
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _billKey = GlobalKey(); // "Try it on a bill" scrolls here
  final _billFocus = FocusNode();

  @override
  void dispose() {
    _billFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final home = ref.watch(homeProvider);
    final user = ref.watch(authProvider.select((s) => s.user));
    final firstName = (user?.name ?? '').trim().split(' ').first;

    // Don't flash the setup steps before we know what the user has.
    if (home.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final bestCard = KeyedSubtree(
      key: _billKey,
      child: BestCardSection(searchFocus: _billFocus),
    );

    if (home.showSetup) {
      return HomeSetupView(
        firstName: firstName,
        initials: user?.initials ?? '?',
        photoUrl: user?.photoUrl,
        stepsDone: home.stepsDone,
        cardCount: home.cardCount,
        circleDone: home.hasCircle,
        onAddCards: () => _openSetup('/add-cards'),
        onBuildCircle: () => _openSetup('/build-circle'),
        footer: [
          if (home.hasCards) ...[const SizedBox(height: 28), bestCard],
        ],
      );
    }

    final circle = ref.watch(circleProvider);
    final dashboard = ref.read(dashboardProvider.notifier);
    // Room for the floating tab bar (62 + 24 margin) + home indicator.
    final bottom = MediaQuery.paddingOf(context).bottom + 62 + 32;

    return ListView(
      padding: EdgeInsets.fromLTRB(
        AppDimens.screenPadding,
        8,
        AppDimens.screenPadding,
        bottom,
      ),
      children: [
        if (home.showAllSet) ...[
          AllSetBanner(
            firstName: firstName,
            cardCount: home.cardCount,
            onTryIt: _tryItOnABill,
            onClose: ref.read(homeProvider.notifier).dismissAllSet,
          ),
          const SizedBox(height: 26),
        ],
        YourCircleCard(
          circle: circle,
          // TODO: open the follow requests screen when it exists.
          onReview: () => context.push('/profile'),
          onExplore: () => dashboard.selectTab(DashboardTab.community),
        ),
        const SizedBox(height: 28),
        bestCard,
      ],
    );
  }

  /// Opens a setup step; back on Home, GET /me/journey again (the server
  /// may have marked the step done meanwhile).
  Future<void> _openSetup(String route) async {
    await context.push(route);
    if (mounted) ref.read(journeyProvider.notifier).load();
  }

  /// Scroll to "Best card for the bill" and open the keyboard.
  Future<void> _tryItOnABill() async {
    final target = _billKey.currentContext;
    if (target == null) return;
    await Scrollable.ensureVisible(
      target,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOut,
    );
    if (mounted) _billFocus.requestFocus();
  }
}
