import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/app_colors.dart' show AppColors;
import '../../../app/app_dimens.dart' show AppDimens;
import '../../../app/app_images.dart' show AppImages;
import '../../../app/app_strings.dart' show AppStrings;
import '../../../shared/custom_button.dart' show CustomButton;
import '../provider/onboarding_provider.dart';
import '../widgets/onboarding_illustrations.dart';
import '../widgets/onboarding_animation.dart';

/// Figma "05 · Onboarding": 3 swipeable intro pages after create profile.
class OnboardingScreen extends ConsumerWidget {
  const OnboardingScreen({super.key});

  static const _pages = [
    _PageData(
      tag: AppStrings.onboarding1Tag,
      title: AppStrings.onboarding1Title,
      body: AppStrings.onboarding1Body,
      lottie: AppImages.onboardingCards,
      illustration: YourCardsIllustration(),
    ),
    _PageData(
      tag: AppStrings.onboarding2Tag,
      title: AppStrings.onboarding2Title,
      body: AppStrings.onboarding2Body,
      lottie: AppImages.onboardingCircle,
      illustration: YourCircleIllustration(),
    ),
    _PageData(
      tag: AppStrings.onboarding3Tag,
      title: AppStrings.onboarding3Title,
      body: AppStrings.onboarding3Body,
      lottie: AppImages.onboardingBill,
      illustration: TheBillIllustration(),
    ),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final page = ref.watch(onboardingProvider);
    final notifier = ref.read(onboardingProvider.notifier);
    final isLast = page == onboardingPageCount - 1;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // "Skip" top-right (hidden on the last page, as in the design).
            SizedBox(
              height: 44,
              child: Align(
                alignment: Alignment.centerRight,
                child: AnimatedOpacity(
                  opacity: isLast ? 0 : 1,
                  duration: const Duration(milliseconds: 200),
                  child: TextButton(
                    onPressed: isLast ? null : notifier.finish,
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.textHint,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppDimens.screenPadding,
                      ),
                    ),
                    child: const Text(
                      AppStrings.skip,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: notifier.pageController,
                itemCount: _pages.length,
                onPageChanged: notifier.onPageChanged,
                itemBuilder: (_, i) => _OnboardingPage(data: _pages[i]),
              ),
            ),
            const SizedBox(height: 16),
            _PageDots(count: _pages.length, current: page),
            const SizedBox(height: 24),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(
          AppDimens.screenPadding,
          0,
          AppDimens.screenPadding,
          16,
        ),
        child: CustomButton(
          cMargin: EdgeInsets.zero,
          text: isLast ? AppStrings.getStarted : AppStrings.next,
          trailingIcon: Icons.arrow_forward,
          action: notifier.next,
        ),
      ),
    );
  }
}

class _PageData {
  const _PageData({
    required this.tag,
    required this.title,
    required this.body,
    required this.illustration,
    this.lottie,
  });

  final String tag;
  final String title;
  final String body;
  final Widget illustration; // shown until / unless the Lottie file exists
  final String? lottie;
}

/// Illustration on top, then tag chip, big title and body text.
class _OnboardingPage extends StatelessWidget {
  const _OnboardingPage({required this.data});

  final _PageData data;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppDimens.screenPadding),
      child: Column(
        children: [
          Expanded(
            child: Center(
              child: OnboardingAnimation(
                asset: data.lottie,
                fallback: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: data.illustration,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.primaryColor.withAlpha(28),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              data.tag,
              style: const TextStyle(
                color: AppColors.primaryColor,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            data.title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.textHeading,
              fontSize: 32,
              height: 1.1,
              letterSpacing: -0.8,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            data.body,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.textHint,
              fontSize: 14,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }
}

/// Active page = 24px blue pill, others = small grey dots.
class _PageDots extends StatelessWidget {
  const _PageDots({required this.count, required this.current});

  final int count;
  final int current;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < count; i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            margin: const EdgeInsets.symmetric(horizontal: 3),
            width: i == current ? 24 : 6,
            height: 6,
            decoration: BoxDecoration(
              color: i == current
                  ? AppColors.primaryColor
                  : AppColors.borderColor,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
      ],
    );
  }
}
