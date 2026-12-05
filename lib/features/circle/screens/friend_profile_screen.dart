import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app/app_colors.dart' show AppColors;
import '../../../app/app_dimens.dart' show AppDimens;
import '../../../app/app_strings.dart' show AppStrings;
import '../../../core/utils/message_utils.dart' show MessageUtils;
import '../../../shared/card_art.dart' show CardArt;
import '../../../shared/confirm_dialog.dart' show showConfirmDialog;
import '../../../shared/action_sheet.dart';
import '../../../shared/page_header.dart' show HeaderIconButton, PageHeader;
import '../../cards/models/credit_card.dart';
import '../../cards/provider/cards_provider.dart';
import '../domain/repo/follow_repo.dart';
import '../models/circle_card.dart';
import '../models/circle_person.dart';
import '../provider/circle_provider.dart';
import '../widgets/person_row.dart' show PersonAvatar;

/// A friend's profile: who they are, "Following" (tap to unfollow) and the
/// cards they share, each with "You have it" or "Apply".
/// Route: /friend/:id, with the [CircleFriend] as `extra` when known.
class FriendProfileScreen extends ConsumerStatefulWidget {
  const FriendProfileScreen({super.key, required this.friendId, this.friend});

  final String friendId;
  final CircleFriend? friend;

  @override
  ConsumerState<FriendProfileScreen> createState() =>
      _FriendProfileScreenState();
}

class _FriendProfileScreenState extends ConsumerState<FriendProfileScreen> {
  bool _unfollowing = false;

  /// GET /users/{id}/cards. The circle list only sends a count
  /// ("sharedCardCount"), not the cards. Null until loaded.
  List<CreditCard>? _cards;
  bool _cardsFailed = false;

  @override
  void initState() {
    super.initState();
    _loadCards();
  }

  Future<void> _loadCards() async {
    final result = await ref
        .read(followRepoProvider)
        .getUserCards(widget.friendId);
    if (!mounted) return;
    setState(() {
      _cardsFailed = result.isRight;
      _cards = result.isRight ? null : result.getLeft();
    });
  }

  Future<void> _unfollow(CircleFriend friend) async {
    final ok = await showConfirmDialog(
      context,
      title: AppStrings.unfollowTitle,
      message: AppStrings.unfollowBody,
      confirmLabel: AppStrings.unfollow,
      icon: Icons.person_remove_outlined,
    );
    if (!ok || !mounted) return;
    setState(() => _unfollowing = true);
    final result = await ref.read(followRepoProvider).unfollow(friend.id);
    if (!mounted) return;
    setState(() => _unfollowing = false);
    if (result.isRight) {
      MessageUtils().showErrorMessage(result.getRight().message);
      return;
    }
    ref.read(circleProvider.notifier).refreshSoon();
    context.pop();
  }

  /// "⋯" -> Block.
  Future<void> _menu(CircleFriend friend) async {
    final action = await showActionSheet<bool>(
      context,
      title: friend.name,
      subtitle: friend.username == null ? null : '@${friend.username}',
      leading: PersonAvatar(
        initials: friend.initials,
        color: friend.color,
        photoUrl: friend.photoUrl,
        size: 48,
      ),
      actions: const [
        SheetAction(
          value: true,
          label: AppStrings.block,
          subtitle: AppStrings.blockHint,
          icon: Icons.block_rounded,
          isDestructive: true,
        ),
      ],
    );
    if (action != true || !mounted) return;
    final ok = await showConfirmDialog(
      context,
      title: AppStrings.blockTitle,
      message: AppStrings.blockBody,
      confirmLabel: AppStrings.block,
      icon: Icons.block_rounded,
    );
    if (!ok || !mounted) return;
    setState(() => _unfollowing = true);
    final result = await ref.read(followRepoProvider).block(friend.id);
    if (!mounted) return;
    setState(() => _unfollowing = false);
    if (result.isRight) {
      MessageUtils().showErrorMessage(result.getRight().message);
      return;
    }
    MessageUtils().showSuccessMessage(AppStrings.userBlocked);
    ref.read(circleProvider.notifier).refreshSoon();
    context.pop();
  }

  /// The card's apply link, else a web search for it.
  /// TODO: drop the search once the API sends "applyUrl" for every card.
  Future<void> _apply(CreditCard card) async {
    final uri = card.applyUrl != null
        ? Uri.tryParse(card.applyUrl!)
        : Uri.https('www.google.com', '/search', {
            'q': '${card.bank} ${card.name} credit card apply',
          });
    final ok =
        uri != null &&
        await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok) MessageUtils().showErrorMessage(AppStrings.cannotOpenLink);
  }

  @override
  Widget build(BuildContext context) {
    final circle = ref.watch(circleProvider);
    final wallet = ref.watch(cardsProvider).myCards;
    // Latest data from the circle; the passed friend until it loads.
    final friend =
        circle.friends.where((f) => f.id == widget.friendId).firstOrNull ??
        widget.friend;
    // Fetched cards; the circle's own (if it sent any) until they load or
    // when the call failed.
    final cards = _cards ?? friend?.cards ?? const <CreditCard>[];
    final loadingCards = _cards == null && !_cardsFailed && cards.isEmpty;

    return Scaffold(
      body: SafeArea(
        child: friend == null
            ? _missing(circle.isLoaded)
            : ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppDimens.screenPadding,
                  8,
                  AppDimens.screenPadding,
                  32,
                ),
                children: [
                  PageHeader(
                    title: AppStrings.profile,
                    onBack: context.pop,
                    trailing: HeaderIconButton(
                      icon: Icons.more_horiz_rounded,
                      onTap: () => _menu(friend),
                    ),
                  ),
                  const SizedBox(height: 20),
                  _Header(
                    friend: friend,
                    cardCount: _cards?.length ?? friend.shownCardCount,
                  ),
                  const SizedBox(height: 18),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: _FollowingButton(
                      busy: _unfollowing,
                      onTap: () => _unfollow(friend),
                    ),
                  ),
                  const SizedBox(height: 30),
                  _CardsTitle(
                    name: friend.firstName,
                    count: _cards?.length ?? friend.shownCardCount,
                    inCommon: cards
                        .where((c) => CircleCard.isHeldIn(wallet, c))
                        .length,
                  ),
                  const SizedBox(height: 12),
                  if (loadingCards)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 32),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else if (cards.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 32),
                      child: Text(
                        AppStrings.noCardsShared,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppColors.textHint,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  for (final card in cards) ...[
                    _FriendCardTile(
                      card: card,
                      youHaveIt: CircleCard.isHeldIn(wallet, card),
                      onApply: () => _apply(card),
                    ),
                    const SizedBox(height: 12),
                  ],
                ],
              ),
      ),
    );
  }

  Widget _missing(bool loaded) => Padding(
    padding: const EdgeInsets.all(AppDimens.screenPadding),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageHeader(title: AppStrings.profile, onBack: context.pop),
        Expanded(
          child: Center(
            child: loaded
                ? const Text(
                    AppStrings.nothingMatches,
                    style: TextStyle(color: AppColors.textHint),
                  )
                : const CircularProgressIndicator(),
          ),
        ),
      ],
    ),
  );
}

/// Big rounded-square avatar, name and "@riyaspends · 4 cards".
class _Header extends StatelessWidget {
  const _Header({required this.friend, required this.cardCount});

  final CircleFriend friend;
  final int cardCount;

  @override
  Widget build(BuildContext context) {
    final n = cardCount;
    return Row(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: SizedBox.square(
            dimension: 72,
            child: friend.photoUrl != null
                ? PersonAvatar(
                    initials: friend.initials,
                    color: friend.color,
                    photoUrl: friend.photoUrl,
                    size: 72,
                  )
                : ColoredBox(
                    color: friend.color,
                    child: Center(
                      child: Text(
                        friend.initials,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                friend.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.textHeading,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                [
                  if (friend.username != null) '@${friend.username}',
                  '$n ${n == 1 ? AppStrings.cardOne : AppStrings.cardMany}',
                ].join(' · '),
                style: const TextStyle(color: AppColors.textHint, fontSize: 14),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _FollowingButton extends StatelessWidget {
  const _FollowingButton({required this.busy, required this.onTap});

  final bool busy;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.buttonSecondary,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: busy ? null : onTap,
        child: Container(
          height: 40,
          constraints: const BoxConstraints(minWidth: 100),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          alignment: Alignment.center,
          child: busy
              ? const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text(
                  AppStrings.following,
                  style: TextStyle(
                    color: AppColors.buttonSecondaryText,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
        ),
      ),
    );
  }
}

/// "Riya's cards (4)" ... "2 in common".
class _CardsTitle extends StatelessWidget {
  const _CardsTitle({
    required this.name,
    required this.count,
    required this.inCommon,
  });

  final String name;
  final int count;
  final int inCommon;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Flexible(
          child: Text(
            '$name${AppStrings.possessiveCards}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.textHeading,
              fontSize: 19,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Container(
          constraints: const BoxConstraints(minWidth: 22),
          height: 22,
          padding: const EdgeInsets.symmetric(horizontal: 6),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppColors.primaryTint,
            borderRadius: BorderRadius.circular(11),
          ),
          child: Text(
            '$count',
            style: const TextStyle(
              color: AppColors.textLink,
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const Spacer(),
        if (inCommon > 0)
          _Chip(
            label: '$inCommon ${AppStrings.inCommon}',
            color: AppColors.success,
            background: AppColors.successTint,
          ),
      ],
    );
  }
}

/// White tile: art, bank, name, perk tags; "Apply ↗" or "✓ You have it".
class _FriendCardTile extends StatelessWidget {
  const _FriendCardTile({
    required this.card,
    required this.youHaveIt,
    required this.onApply,
  });

  final CreditCard card;
  final bool youHaveIt;
  final VoidCallback onApply;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CardArt.of(card, width: 62),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      card.bank,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textHint,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.3,
                      ),
                    ),
                    Text(
                      card.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textHeading,
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              if (youHaveIt)
                const _Chip(
                  label: AppStrings.youHaveIt,
                  icon: Icons.check_circle_rounded,
                  color: AppColors.success,
                  background: AppColors.successTint,
                )
              else
                _ApplyButton(onTap: onApply),
            ],
          ),
          if (card.tags.isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [for (final t in card.tags) _TagChip(tag: t)],
            ),
          ],
        ],
      ),
    );
  }
}

class _ApplyButton extends StatelessWidget {
  const _ApplyButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.buttonPrimary,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 9),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                AppStrings.apply,
                style: TextStyle(
                  color: AppColors.buttonPrimaryText,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(width: 6),
              Icon(
                Icons.north_east_rounded,
                size: 16,
                color: AppColors.buttonPrimaryText,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TagChip extends StatelessWidget {
  const _TagChip({required this.tag});

  final CardTag tag;

  static const _colors = {
    TagTone.green: (AppColors.tagGreen, AppColors.tagGreenTint),
    TagTone.blue: (AppColors.tagBlue, AppColors.tagBlueTint),
    TagTone.orange: (AppColors.tagOrange, AppColors.tagOrangeTint),
    TagTone.purple: (AppColors.tagPurple, AppColors.tagPurpleTint),
  };

  @override
  Widget build(BuildContext context) {
    final (fg, bg) = _colors[tag.tone]!;
    return _Chip(
      label: tag.label,
      icon: tag.starred ? Icons.star_rounded : null,
      color: fg,
      background: bg,
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.color,
    required this.background,
    this.icon,
  });

  final String label;
  final Color color;
  final Color background;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(9),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 5),
          ],
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
