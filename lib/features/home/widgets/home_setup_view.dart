import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../app/app_colors.dart' show AppColors;
import '../../../app/app_dimens.dart' show AppDimens;
import '../../../app/app_strings.dart' show AppStrings;
import '../../../shared/initials_avatar.dart' show InitialsAvatar;
import '../../../shared/profile_photo.dart' show ProfilePhoto;

/// Figma "06 · Home" (setup not finished):
/// blue welcome card with 0/2 progress + "Add your cards" / "Build your circle",
/// then [footer] (e.g. "Best card for the bill" once a card is added).
class HomeSetupView extends StatelessWidget {
  const HomeSetupView({
    super.key,
    required this.firstName,
    required this.initials,
    required this.photoUrl,
    required this.stepsDone,
    required this.cardCount,
    required this.circleDone,
    required this.onAddCards,
    required this.onBuildCircle,
    this.footer = const [],
  });

  final String firstName;
  final String initials;
  final String? photoUrl;
  final int stepsDone; // 0..2
  final int cardCount; // step 1 done when > 0
  final bool circleDone;
  final VoidCallback onAddCards;
  final VoidCallback onBuildCircle;
  final List<Widget> footer;

  bool get cardsDone => cardCount > 0;

  static const int _totalSteps = 2;

  @override
  Widget build(BuildContext context) {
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
        _WelcomeCard(name: firstName, done: stepsDone, total: _totalSteps),
        const SizedBox(height: 10),
        _StepCard(
          step: 1,
          title: AppStrings.addYourCards,
          body: cardsDone
              ? '$cardCount ${cardCount == 1 ? AppStrings.cardAddedTapToChange : AppStrings.cardsAddedTapToChange}'
              : AppStrings.addYourCardsBody,
          illustration: const _CardsIllustration(),
          isDone: cardsDone,
          onTap: onAddCards,
        ),
        const SizedBox(height: 10),
        _StepCard(
          step: 2,
          title: AppStrings.buildYourCircle,
          body: AppStrings.buildYourCircleBody,
          illustration: _CircleIllustration(
            initials: initials,
            photoUrl: photoUrl,
          ),
          isDone: circleDone,
          onTap: onBuildCircle,
        ),
        ...footer,
      ],
    );
  }
}

// ---------------- Welcome card ----------------

class _WelcomeCard extends StatelessWidget {
  const _WelcomeCard({
    required this.name,
    required this.done,
    required this.total,
  });

  final String name;
  final int done;
  final int total;

  static const _radius = 24.0;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(_radius),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryColor.withAlpha(70),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(_radius),
        child: Stack(
          children: [
            // Base gradient: deep blue -> app blue.
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color.lerp(AppColors.primaryColor, Colors.black, 0.08)!,
                      AppColors.primaryColor,
                    ],
                  ),
                ),
              ),
            ),
            // Soft light glow on the right, like the design.
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: const Alignment(0.9, -0.2),
                    radius: 1.0,
                    colors: [
                      AppColors.colorWhite.withAlpha(70),
                      AppColors.colorWhite.withAlpha(0),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: _Chip(
                            name.isEmpty
                                ? AppStrings.welcome
                                : '${AppStrings.welcome}, $name',
                          ),
                        ),
                      ),
                      _ProgressRing(done: done, total: total),
                    ],
                  ),
                  const SizedBox(height: 2),
                  const Text(
                    AppStrings.setupTitle,
                    style: TextStyle(
                      color: AppColors.colorWhite,
                      fontSize: 22,
                      height: 1.2,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Padding(
                    padding: const EdgeInsets.only(right: 40),
                    child: Text(
                      AppStrings.setupBody,
                      style: TextStyle(
                        color: AppColors.colorWhite.withAlpha(215),
                        fontSize: 14,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// "Welcome, Aarav" translucent pill.
class _Chip extends StatelessWidget {
  const _Chip(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.colorWhite.withAlpha(45),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          color: AppColors.colorWhite,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

/// "0/2" inside a ring that fills as steps get done.
class _ProgressRing extends StatelessWidget {
  const _ProgressRing({required this.done, required this.total});
  final int done;
  final int total;

  static const double _size = 50;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: _size,
      child: Stack(
        fit: StackFit.expand,
        children: [
          CircularProgressIndicator(
            value: total == 0 ? 0 : done / total,
            strokeWidth: 4,
            strokeCap: StrokeCap.round,
            color: AppColors.colorWhite,
            backgroundColor: AppColors.colorWhite.withAlpha(60),
          ),
          Center(
            child: Text(
              '$done/$total',
              style: const TextStyle(
                color: AppColors.colorWhite,
                fontSize: 15,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------- Step card ----------------

class _StepCard extends StatelessWidget {
  const _StepCard({
    required this.step,
    required this.title,
    required this.body,
    required this.illustration,
    required this.isDone,
    required this.onTap,
  });

  final int step;
  final String title;
  final String body;
  final Widget illustration;
  final bool isDone;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.colorWhite,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: BorderSide(
          color: isDone
              ? AppColors.colorGreen.withAlpha(140)
              : AppColors.borderColor,
          width: isDone ? 1.5 : 1,
        ),
      ),
      child: InkWell(
        onTap: onTap, // done steps can still be opened to change
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 16, 14, 16),
          child: Row(
            children: [
              SizedBox.square(dimension: 80, child: illustration),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${AppStrings.step} $step',
                      style: TextStyle(
                        color: isDone
                            ? AppColors.colorGreen
                            : AppColors.primaryColor,
                        fontSize: 11,
                        letterSpacing: 0.6,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      title,
                      style: const TextStyle(
                        color: AppColors.colorBlack,
                        fontSize: 17,
                        height: 1.25,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      body,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 13,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: isDone ? AppColors.colorGreen : AppColors.primaryColor,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isDone ? Icons.check_rounded : Icons.arrow_forward_rounded,
                  size: 18,
                  color: AppColors.colorWhite,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------- Illustrations ----------------
// Drawn in code as stand-ins. Swap for the exported Figma artwork
// (assets/img/...) when available.

/// Tilted dark card with a chip + a round mail badge.
class _CardsIllustration extends StatelessWidget {
  const _CardsIllustration();

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        // Back card.
        Positioned(
          left: 8,
          top: 14,
          child: Transform.rotate(
            angle: -0.28,
            child: _card(const Color(0xFF2B3140)),
          ),
        ),
        // Front card.
        Positioned(
          left: 4,
          top: 24,
          child: Transform.rotate(
            angle: -0.12,
            child: Stack(
              children: [
                _card(const Color(0xFF151A24)),
                // Gold chip.
                Positioned(
                  left: 8,
                  top: 16,
                  child: Container(
                    width: 11,
                    height: 9,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE4C76B),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                // Green swoosh accent.
                Positioned(
                  right: -6,
                  top: -10,
                  child: Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: const Color(0xFF7BC47F).withAlpha(200),
                        width: 2,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        // Mail badge (import from email).
        Positioned(
          right: 2,
          bottom: 10,
          child: Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: AppColors.colorWhite,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.colorBlack.withAlpha(30),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: const Icon(
              Icons.mail_rounded,
              size: 15,
              color: AppColors.colorRed,
            ),
          ),
        ),
      ],
    );
  }

  Widget _card(Color color) => Container(
    width: 58,
    height: 38,
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(6),
      boxShadow: [
        BoxShadow(
          color: AppColors.colorBlack.withAlpha(40),
          blurRadius: 6,
          offset: const Offset(0, 3),
        ),
      ],
    ),
  );
}

/// The user in the middle of a dashed ring, friends around it.
class _CircleIllustration extends StatelessWidget {
  const _CircleIllustration({required this.initials, required this.photoUrl});

  final String initials;
  final String? photoUrl;

  static const _friends = [
    (Color(0xFF2EC4B6), -2.4), // teal, top-left
    (Color(0xFFF4A261), -0.25), // orange, right
    (Color(0xFFE63971), 2.05), // pink, bottom-left
  ];

  @override
  Widget build(BuildContext context) {
    const size = 80.0;
    const ring = 30.0; // ring radius
    const center = Offset(size / 2, size / 2);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        const Positioned.fill(child: CustomPaint(painter: _DashedRing(ring))),
        // The user.
        Positioned(
          left: center.dx - 17,
          top: center.dy - 17,
          child: Container(
            padding: const EdgeInsets.all(2),
            decoration: const BoxDecoration(
              color: AppColors.primaryColor,
              shape: BoxShape.circle,
            ),
            child: ProfilePhoto(
              size: 30,
              photoUrl: photoUrl,
              placeholder: InitialsAvatar(initials: initials, size: 30),
            ),
          ),
        ),
        // Friends on the ring.
        for (final (color, angle) in _friends)
          Positioned(
            left: center.dx + ring * math.cos(angle) - 11,
            top: center.dy + ring * math.sin(angle) - 11,
            child: Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.colorWhite, width: 2),
              ),
              child: const Icon(
                Icons.person_rounded,
                size: 13,
                color: AppColors.colorWhite,
              ),
            ),
          ),
      ],
    );
  }
}

class _DashedRing extends CustomPainter {
  const _DashedRing(this.radius);
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.primaryColor.withAlpha(90)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    final rect = Rect.fromCircle(
      center: size.center(Offset.zero),
      radius: radius,
    );
    const dashes = 28;
    const sweep = 2 * math.pi / dashes;
    for (var i = 0; i < dashes; i++) {
      canvas.drawArc(rect, i * sweep, sweep * 0.55, false, paint);
    }
  }

  @override
  bool shouldRepaint(_DashedRing old) => old.radius != radius;
}
