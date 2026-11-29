import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/provider/auth_provider.dart';

/// Number of intro pages (01 · Your cards, 02 · Your circle, 03 · The bill).
const onboardingPageCount = 3;

/// Onboarding screens shown once, right after a new user creates a profile.
/// Holds the PageController so the screen has no variables of its own.
class OnboardingNotifier extends Notifier<int> {
  final pageController = PageController();

  @override
  int build() {
    ref.onDispose(pageController.dispose);
    return 0; // current page
  }

  bool get isLastPage => state == onboardingPageCount - 1;

  /// PageView swipe.
  void onPageChanged(int page) => state = page;

  /// Next -> next page. On the last page "Get started" -> dashboard.
  void next() {
    if (isLastPage) {
      finish();
      return;
    }
    pageController.nextPage(
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
    );
  }

  /// Skip / Get started -> router moves to the dashboard.
  void finish() => ref.read(authProvider.notifier).finishOnboarding();
}

final onboardingProvider =
    NotifierProvider.autoDispose<OnboardingNotifier, int>(
      OnboardingNotifier.new,
    );
