import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

/// Plays the page's Lottie animation (looping).
/// If there is no asset, or the file is missing / broken, shows [fallback]
/// (the widget illustration), so the screen works before the files are added.
class OnboardingAnimation extends StatelessWidget {
  const OnboardingAnimation({super.key, this.asset, required this.fallback});

  final String? asset; // e.g. assets/lottie/onboarding_cards.json
  final Widget fallback;

  @override
  Widget build(BuildContext context) {
    if (asset == null) return fallback;
    return Lottie.asset(
      asset!,
      fit: BoxFit.contain,
      repeat: true,
      frameRate: FrameRate.max, // smooth on 120 Hz screens
      errorBuilder: (_, _, _) => fallback,
    );
  }
}
