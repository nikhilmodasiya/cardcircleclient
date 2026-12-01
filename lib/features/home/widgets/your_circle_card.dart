import 'package:flutter/material.dart';

import '../../../app/app_colors.dart' show AppColors;
import '../../../app/app_strings.dart' show AppStrings;
import '../../../shared/card_art.dart' show CardArt;
import '../../cards/models/credit_card.dart' show CardDesign;
import '../../circle/models/circle_person.dart';
import '../../circle/provider/circle_provider.dart';
import '../../circle/widgets/person_row.dart' show PersonAvatar;
import 'home_section_title.dart';

/// "Your circle": fanned friends' cards, "8 cards across 5 friends",
/// pending / incoming requests and "Explore your circle →".
class YourCircleCard extends StatelessWidget {
  const YourCircleCard({
    super.key,
    required this.circle,
    required this.onReview,
    required this.onExplore,
  });

  final CircleState circle;
  final VoidCallback onReview;
  final VoidCallback onExplore;

  @override
  Widget build(BuildContext context) {
    final friends = circle.friends.length;
    final pending = circle.pendingRequests;
    final incoming = circle.incomingRequests;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HomeSectionTitle(AppStrings.yourCircle, count: friends),
        Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: AppColors.borderColor),
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: [0, 0.45],
              colors: [AppColors.accentTint, AppColors.surface],
            ),
          ),
          padding: const EdgeInsets.fromLTRB(14, 0, 14, 16),
          child: Column(
            children: [
              _CardFan(friends: circle.friends),
              Text(
                '${circle.cardCount}',
                style: const TextStyle(
                  color: AppColors.textHeading,
                  fontSize: 46,
                  height: 1.05,
                  fontWeight: FontWeight.w900,
                ),
              ),
              Text(
                '${AppStrings.cardsAcross} $friends '
                '${friends == 1 ? AppStrings.friend : AppStrings.friends}',
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (pending > 0) ...[
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.schedule_rounded,
                      size: 15,
                      color: AppColors.textHint,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '$pending ${pending == 1 ? AppStrings.requestPending : AppStrings.requestsPending}',
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ],
              // Always shown, so followers / requests are one tap away.
              SizedBox(height: pending > 0 ? 6 : 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.person_add_alt_rounded,
                    size: 16,
                    color: incoming > 0
                        ? AppColors.primaryColor
                        : AppColors.textHint,
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: incoming > 0
                        ? Text.rich(
                            TextSpan(
                              children: [
                                TextSpan(
                                  text: '$incoming ',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                TextSpan(
                                  text: incoming == 1
                                      ? AppStrings.personWantsToFollow
                                      : AppStrings.peopleWantToFollow,
                                ),
                              ],
                            ),
                            style: const TextStyle(
                              color: AppColors.textHeading,
                              fontSize: 14,
                            ),
                          )
                        : const Text(
                            AppStrings.noNewFollowRequests,
                            style: TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 14,
                            ),
                          ),
                  ),
                  TextButton(
                    onPressed: onReview,
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      minimumSize: const Size(0, 32),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: const Text(
                      AppStrings.review,
                      style: TextStyle(
                        color: AppColors.textLink,
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              _ExploreButton(onTap: onExplore),
            ],
          ),
        ),
      ],
    );
  }
}

/// Friends' cards fanned out in an arc, each with the friend's avatar.
class _CardFan extends StatelessWidget {
  const _CardFan({required this.friends});

  final List<CircleFriend> friends;

  static const double _height = 140;
  static const double _cardW = 96;
  static const double _spread = 56; // x gap between cards
  static const double _avatar = 28;

  @override
  Widget build(BuildContext context) {
    final shown = friends.take(5).toList();
    final mid = (shown.length - 1) / 2;
    const cardH = _cardW / CardArt.ratio;

    return SizedBox(
      height: _height,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final cx = constraints.maxWidth / 2;
          final cards = <Widget>[];
          final avatars = <Widget>[];
          for (var i = 0; i < shown.length; i++) {
            final friend = shown[i];
            final k = i - mid;
            final x = cx + k * _spread - _cardW / 2;
            final y = 34 + k * k * 7;
            cards.add(
              Positioned(
                left: x,
                top: y,
                child: Transform.rotate(
                  angle: k * 0.14,
                  child: friend.cards.isEmpty
                      ? const CardArt(
                          design: CardDesign.fallback,
                          width: _cardW,
                          showShadow: true,
                        )
                      : CardArt.of(
                          friend.cards.first,
                          width: _cardW,
                          showShadow: true,
                        ),
                ),
              ),
            );
            avatars.add(
              Positioned(
                left: x + 6 + k * 2,
                top: y + cardH - _avatar / 2 + k.abs() * 4,
                child: PersonAvatar(
                  initials: friend.initials,
                  color: friend.color,
                  photoUrl: friend.photoUrl,
                  size: _avatar,
                  borderColor: AppColors.surface,
                ),
              ),
            );
          }
          return Stack(
            clipBehavior: Clip.none,
            children: [...cards, ...avatars],
          );
        },
      ),
    );
  }
}

class _ExploreButton extends StatelessWidget {
  const _ExploreButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: AppColors.buttonPrimary.withAlpha(80),
            blurRadius: 22,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: AppColors.buttonPrimary,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: const SizedBox(
            height: 54,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  AppStrings.exploreYourCircle,
                  style: TextStyle(
                    color: AppColors.onColor,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(width: 8),
                Icon(
                  Icons.arrow_forward_rounded,
                  size: 18,
                  color: AppColors.onColor,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
