import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/app_dimens.dart' show AppDimens;
import '../../auth/provider/auth_provider.dart';
import '../../circle/provider/circle_provider.dart';
import '../provider/home_provider.dart';
import '../provider/journey_provider.dart';
import '../widgets/all_set_banner.dart';
import '../widgets/best_card_section.dart';
import '../widgets/home_setup_view.dart';
import '../widgets/home_skeleton.dart';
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

    // First load only: don't flash the setup steps before we know what the
    // user has. Later reloads keep the last data on screen (no skeleton).
    if (home.isLoading) return const HomeSkeleton();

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
        onBuildCircle: () =>
            _openSetup(home.hasCircle ? '/add-people' : '/build-circle'),
        footer: [
          if (home.hasCards) ...[const SizedBox(height: 28), bestCard],
        ],
      );
    }

    final circle = ref.watch(circleProvider);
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
          onReview: _openRequests,
          onExplore: () => _openCircle('/circle'),
        ),
        const SizedBox(height: 28),
        bestCard,
      ],
    );
  }

  /// Opens a setup step / circle screen. Back on Home, GET /me/journey and
  /// the circle again: steps, friends and request counts may have changed.
  Future<void> _openSetup(String route) async {
    await context.push(route);
    if (!mounted) return;
    ref.read(journeyProvider.notifier).load();
    ref.read(circleProvider.notifier).load();
  }

  /// Follow requests (Your people · Followers).
  Future<void> _openRequests() => _openSetup('/your-people');

  Future<void> _openCircle(String route) => _openSetup(route);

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
