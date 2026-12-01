import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../app/app_colors.dart' show AppColors, IllustrationColors;

/// Onboarding artwork drawn with widgets (no image assets).
/// Each illustration has a fixed size; the screen scales it down to fit.

const _navy = IllustrationColors.navy;
const _navyDark = IllustrationColors.navyDark;
const _ring = IllustrationColors.ring;

double _deg(double d) => d * math.pi / 180;

// ---------------------------------------------------------------------------
// 01 · Your cards
// ---------------------------------------------------------------------------

/// Navy card with a "Hidden 5%" tag, a ghost card behind it and a
/// "+₹12,400" savings badge.
class YourCardsIllustration extends StatelessWidget {
  const YourCardsIllustration({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 320,
      height: 240,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Ghost card behind, tilted.
          Positioned(
            left: 30,
            top: 70,
            child: Transform.rotate(
              angle: _deg(-10),
              child: _CardShape(
                width: 240,
                height: 150,
                color: AppColors.surface.withAlpha(150),
                shadow: false,
              ),
            ),
          ),
          Positioned(
            left: 45,
            top: 45,
            child: Transform.rotate(angle: _deg(-4), child: const _BigCard()),
          ),
          const Positioned(
            right: 18,
            top: 22,
            child: _Badge(
              text: '+₹12,400',
              textColor: AppColors.success,
              background: AppColors.surface,
            ),
          ),
        ],
      ),
    );
  }
}

class _BigCard extends StatelessWidget {
  const _BigCard();

  @override
  Widget build(BuildContext context) {
    return _CardShape(
      width: 240,
      height: 150,
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [_navy, _navyDark],
      ),
      child: Stack(
        children: [
          // Soft light circle top-right.
          Positioned(
            right: -40,
            top: -50,
            child: Container(
              width: 160,
              height: 160,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.onColor.withAlpha(18), // glow on the card
              ),
            ),
          ),
          const Positioned(left: 20, top: 52, child: _Chip()),
          Positioned(
            left: 20,
            bottom: 18,
            child: Text(
              '••••  4471',
              style: TextStyle(
                color: AppColors.onColor.withAlpha(190),
                fontSize: 12,
                letterSpacing: 1.2,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Positioned(
            right: 16,
            bottom: 14,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Text(
                'Hidden 5%',
                style: TextStyle(
                  color: _navy,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 02 · Your circle
// ---------------------------------------------------------------------------

/// "You" in the middle, friends around you, each bringing a card.
class YourCircleIllustration extends StatelessWidget {
  const YourCircleIllustration({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 320,
      height: 260,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          const _Rings(),
          // Friends' cards fanned around the centre.
          _floatingCard(left: 28, top: 40, angle: -14, color: _navy),
          _floatingCard(
            right: 24,
            top: 52,
            angle: 12,
            color: IllustrationColors.cardEmerald,
          ),
          _floatingCard(
            left: 120,
            bottom: 14,
            angle: -4,
            color: IllustrationColors.cardPurple,
          ),
          // You.
          Container(
            width: 84,
            height: 84,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.primaryColor,
              border: Border.all(color: AppColors.surface, width: 4),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primaryColor.withAlpha(80),
                  blurRadius: 24,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: const Icon(Icons.person, color: AppColors.onColor, size: 44),
          ),
          const Positioned(
            left: 20,
            top: 18,
            child: _Avatar(color: IllustrationColors.personPink),
          ),
          const Positioned(
            right: 18,
            top: 30,
            child: _Avatar(color: IllustrationColors.personCyan),
          ),
          const Positioned(
            left: 100,
            bottom: 6,
            child: _Avatar(color: IllustrationColors.personAmber),
          ),
          const Positioned(
            right: 34,
            bottom: 52,
            child: _Badge(
              text: '3 friends · 7 cards',
              textColor: AppColors.onColor,
              background: AppColors.success,
            ),
          ),
        ],
      ),
    );
  }

  Widget _floatingCard({
    double? left,
    double? right,
    double? top,
    double? bottom,
    required double angle,
    required Color color,
  }) {
    return Positioned(
      left: left,
      right: right,
      top: top,
      bottom: bottom,
      child: Transform.rotate(
        angle: _deg(angle),
        child: _CardShape(
          width: 86,
          height: 54,
          radius: 8,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [color, Color.lerp(color, AppColors.shadow, 0.35)!],
          ),
          child: const Padding(
            padding: EdgeInsets.only(left: 10, top: 18),
            child: _Chip(scale: 0.5),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 03 · The bill
// ---------------------------------------------------------------------------

/// Best card in the centre with the bill and "+₹640 back",
/// friends and their (greyed out) cards around the table.
class TheBillIllustration extends StatelessWidget {
  const TheBillIllustration({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 320,
      height: 260,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          const _Rings(),
          // Blue glow behind the winning card.
          Container(
            width: 130,
            height: 130,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  AppColors.primaryColor.withAlpha(45),
                  AppColors.primaryColor.withAlpha(0),
                ],
              ),
            ),
          ),
          // Other people's cards (losing), grey and tilted.
          _greyCard(left: 34, top: 50, angle: -12),
          _greyCard(left: 36, bottom: 40, angle: 6),
          _greyCard(right: 30, bottom: 44, angle: -8),
          // Winning card + bill.
          Transform.translate(
            offset: const Offset(0, -14),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Transform.rotate(
                  angle: _deg(-6),
                  child: _CardShape(
                    width: 84,
                    height: 56,
                    radius: 9,
                    border: Border.all(
                      color: AppColors.primaryColor,
                      width: 2.5,
                    ),
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: IllustrationColors.cardBlack,
                    ),
                    child: Stack(
                      children: [
                        Positioned(
                          right: -20,
                          top: -26,
                          child: Container(
                            width: 70,
                            height: 70,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: IllustrationColors.accentLime,
                                width: 1.5,
                              ),
                            ),
                          ),
                        ),
                        const Positioned(
                          left: 10,
                          top: 18,
                          child: _Chip(scale: 0.55),
                        ),
                      ],
                    ),
                  ),
                ),
                const _Receipt(amount: '₹6,400'),
              ],
            ),
          ),
          const Positioned(
            bottom: 48,
            child: _Badge(
              text: '+₹640 back',
              icon: Icons.auto_awesome,
              textColor: AppColors.onColor,
              background: AppColors.success,
            ),
          ),
          const Positioned(
            left: 14,
            top: 26,
            child: _Avatar(color: IllustrationColors.personPink),
          ),
          const Positioned(
            right: 14,
            top: 26,
            child: _Avatar(color: IllustrationColors.personCyan),
          ),
          const Positioned(
            left: 14,
            bottom: 28,
            child: _Avatar(color: IllustrationColors.personAmber),
          ),
          const Positioned(
            right: 14,
            bottom: 28,
            child: _Avatar(color: IllustrationColors.personLime),
          ),
        ],
      ),
    );
  }

  Widget _greyCard({
    double? left,
    double? right,
    double? top,
    double? bottom,
    required double angle,
  }) {
    return Positioned(
      left: left,
      right: right,
      top: top,
      bottom: bottom,
      child: Transform.rotate(
        angle: _deg(angle),
        child: Opacity(
          opacity: 0.7,
          child: _CardShape(
            width: 64,
            height: 40,
            radius: 6,
            gradient: const LinearGradient(
              colors: IllustrationColors.cardSilver,
            ),
            child: const Padding(
              padding: EdgeInsets.only(left: 8, top: 12),
              child: _Chip(scale: 0.4, color: IllustrationColors.chipSilver),
            ),
          ),
        ),
      ),
    );
  }
}

class _Receipt extends StatelessWidget {
  const _Receipt({required this.amount});

  final String amount;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 64,
      padding: const EdgeInsets.fromLTRB(6, 6, 6, 6),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(4)),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow.withAlpha(20),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: List.generate(
              8,
              (_) => Expanded(
                child: Container(
                  height: 1,
                  margin: const EdgeInsets.symmetric(horizontal: 1),
                  color: AppColors.borderColor,
                ),
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            amount,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Shared pieces
// ---------------------------------------------------------------------------

/// Two concentric circles: grey ring with a white disc inside.
class _Rings extends StatelessWidget {
  const _Rings();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 200,
      height: 200,
      padding: const EdgeInsets.all(18),
      decoration: const BoxDecoration(shape: BoxShape.circle, color: _ring),
      child: Container(
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.surface,
        ),
      ),
    );
  }
}

class _CardShape extends StatelessWidget {
  const _CardShape({
    required this.width,
    required this.height,
    this.radius = 14,
    this.color,
    this.gradient,
    this.border,
    this.shadow = true,
    this.child,
  });

  final double width;
  final double height;
  final double radius;
  final Color? color;
  final Gradient? gradient;
  final BoxBorder? border;
  final bool shadow;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: color,
        gradient: gradient,
        border: border,
        borderRadius: BorderRadius.circular(radius),
        boxShadow: shadow
            ? [
                BoxShadow(
                  color: AppColors.shadow.withAlpha(40),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ]
            : null,
      ),
      child: child,
    );
  }
}

/// Gold EMV chip.
class _Chip extends StatelessWidget {
  const _Chip({this.scale = 1, this.color});

  final double scale;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 30 * scale,
      height: 22 * scale,
      decoration: BoxDecoration(
        color: color,
        gradient: color == null
            ? const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: AppColors.cardChipGradient,
              )
            : null,
        borderRadius: BorderRadius.circular(4 * scale),
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 30,
      height: 30,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
        border: Border.all(color: AppColors.surface, width: 2),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow.withAlpha(25),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: const Icon(Icons.person, color: AppColors.onColor, size: 18),
    );
  }
}

/// Rounded pill, e.g. "+₹12,400" or "✦ +₹640 back".
class _Badge extends StatelessWidget {
  const _Badge({
    required this.text,
    required this.textColor,
    required this.background,
    this.icon,
  });

  final String text;
  final Color textColor;
  final Color background;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.surface, width: 2),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow.withAlpha(30),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, color: textColor, size: 14),
            const SizedBox(width: 5),
          ],
          Text(
            text,
            style: TextStyle(
              color: textColor,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
