import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/app_colors.dart' show AppColors;
import '../../../app/app_dimens.dart' show AppDimens;
import '../../../app/app_strings.dart' show AppStrings;
import '../../../shared/card_art.dart' show CardArt;
import '../../../shared/list_group.dart' show ListGroup, SectionLabel;
import '../../../shared/page_header.dart' show HeaderIconButton, PageHeader;
import '../../../shared/search_field.dart' show SearchField;
import '../../../shared/segmented_tabs.dart' show SegmentedTabs;
import '../../cards/models/credit_card.dart';
import '../../cards/provider/cards_provider.dart';
import '../models/circle_card.dart';
import '../models/circle_person.dart';
import '../models/group.dart';
import '../provider/circle_provider.dart';
import '../provider/groups_provider.dart';
import '../widgets/circle_sheets.dart';
import '../widgets/group_sheets.dart';
import '../widgets/person_row.dart' show PersonAvatar;

enum _CircleTab { friends, cards }

/// "Your circle": groups, friends the user follows and the cards they share.
/// Header: Your people (requests, followers), Add people (Build circle).
/// "+" -> New group.
/// Opened from Home "Explore your circle".
class YourCircleScreen extends ConsumerStatefulWidget {
  const YourCircleScreen({super.key});

  @override
  ConsumerState<YourCircleScreen> createState() => _YourCircleScreenState();
}

class _YourCircleScreenState extends ConsumerState<YourCircleScreen> {
  _CircleTab _tab = _CircleTab.friends;
  String _query = '';

  /// Opens [route]; back here, reload the circle (it may have changed).
  Future<void> _open(String route) async {
    await context.push(route);
    if (mounted) ref.read(circleProvider.notifier).load();
  }

  /// Friend profile (their cards, Following / unfollow).
  /// Someone the user follows -> friend profile (their cards, unfollow).
  /// A follower the user doesn't follow -> Your people · Followers.
  void _openFriend(CircleFriend f) => f.youFollow
      ? context.push('/friend/${f.id}', extra: f)
      : _open('/your-people?tab=followers');

  /// Group member -> their profile (with circle data when we have it).
  Future<void> _reload() async {
    await Future.wait([
      ref.read(circleProvider.notifier).load(),
      ref.read(groupsProvider.notifier).load(),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final circle = ref.watch(circleProvider);
    final wallet = ref.watch(cardsProvider).myCards;
    final allGroups = ref.watch(groupsProvider).groups;
    final q = _query.trim().toLowerCase();
    final groups = q.isEmpty
        ? allGroups
        : allGroups.where((g) => g.name.toLowerCase().contains(q)).toList();

    final friends = q.isEmpty
        ? circle.friends
        : circle.friends
              .where((f) => f.name.toLowerCase().contains(q))
              .toList();
    final allCards = CircleCard.fromFriends(circle.friends);
    final cards = q.isEmpty
        ? allCards
        : allCards.where((c) => c.matches(q)).toList();

    final Widget body;
    if (!circle.isLoaded) {
      body = const Center(child: CircularProgressIndicator());
    } else if (_tab == _CircleTab.friends) {
      body = friends.isEmpty && groups.isEmpty
          ? _Empty(
              q.isEmpty
                  ? AppStrings.noFriendsInCircle
                  : AppStrings.nothingMatches,
            )
          : ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(
                AppDimens.screenPadding,
                0,
                AppDimens.screenPadding,
                110, // room for the "+" button
              ),
              children: [
                if (groups.isNotEmpty) ...[
                  const SectionLabel(AppStrings.groups),
                  ListGroup(
                    children: [
                      for (final g in groups)
                        _GroupRow(
                          group: g,
                          onTap: () => showEditGroupSheet(
                            context,
                            group: g,
                            friends: circle.friends,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  if (friends.isNotEmpty)
                    const SectionLabel(AppStrings.tabFriends),
                ],
                if (friends.isNotEmpty)
                  ListGroup(
                    children: [
                      for (final f in friends)
                        _FriendRow(friend: f, onTap: () => _openFriend(f)),
                    ],
                  ),
              ],
            );
    } else {
      body = cards.isEmpty
          ? _Empty(
              q.isEmpty
                  ? AppStrings.noCardsInCircle
                  : AppStrings.nothingMatches,
            )
          : LayoutBuilder(
              builder: (context, box) => GridView.builder(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(
                  AppDimens.screenPadding,
                  0,
                  AppDimens.screenPadding,
                  110,
                ),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  mainAxisExtent: _CardTile.heightFor(
                    (box.maxWidth - AppDimens.screenPadding * 2 - 12) / 2,
                    MediaQuery.textScalerOf(context),
                  ),
                ),
                itemCount: cards.length,
                itemBuilder: (_, i) => _CardTile(
                  item: cards[i],
                  youToo: CircleCard.isHeldIn(wallet, cards[i].card),
                  onTap: () => showCardHoldersSheet(
                    context,
                    item: cards[i],
                    onFriend: _openFriend,
                  ),
                ),
              ),
            );
    }

    return Scaffold(
      floatingActionButton: _AddButton(
        onTap: () => showNewGroupSheet(context, friends: circle.friends),
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppDimens.screenPadding,
                8,
                AppDimens.screenPadding,
                0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  PageHeader(
                    title: AppStrings.yourCircle,
                    onBack: context.pop,
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        HeaderIconButton(
                          icon: Icons.people_alt_outlined,
                          tooltip: AppStrings.yourPeople,
                          onTap: () => _open('/your-people'),
                        ),
                        const SizedBox(width: 8),
                        HeaderIconButton(
                          icon: Icons.person_add_alt_outlined,
                          tooltip: AppStrings.addPeople,
                          onTap: () => _open('/add-people'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  SearchField(
                    hint: AppStrings.searchFriendOrCard,
                    fillColor: AppColors.surfaceMuted,
                    showBorder: false,
                    height: 48,
                    radius: 14,
                    onChanged: (v) => setState(() => _query = v),
                  ),
                  const SizedBox(height: 14),
                  SegmentedTabs<_CircleTab>(
                    values: _CircleTab.values,
                    selected: _tab,
                    onSelect: (t) => setState(() => _tab = t),
                    labelOf: (t) => t == _CircleTab.friends
                        ? AppStrings.tabFriends
                        : AppStrings.tabCards,
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
            Expanded(
              child: RefreshIndicator(onRefresh: _reload, child: body),
            ),
          ],
        ),
      ),
    );
  }
}

class _FriendRow extends StatelessWidget {
  const _FriendRow({required this.friend, required this.onTap});

  final CircleFriend friend;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final n = friend.shownCardCount;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
        child: Row(
          children: [
            PersonAvatar(
              initials: friend.initials,
              color: friend.color,
              photoUrl: friend.photoUrl,
              size: 42,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    friend.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.textHeading,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    friend.youFollow
                        ? '$n ${n == 1 ? AppStrings.cardOne : AppStrings.cardMany}'
                        : AppStrings.followsYou,
                    style: const TextStyle(
                      color: AppColors.textHint,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              size: 24,
              color: AppColors.textHint,
            ),
          ],
        ),
      ),
    );
  }
}

/// Group icon, name, "N people", chevron.
class _GroupRow extends StatelessWidget {
  const _GroupRow({required this.group, required this.onTap});

  final CircleGroup group;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: const BoxDecoration(
                color: AppColors.primaryTint,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.groups_rounded,
                size: 22,
                color: AppColors.primaryColor,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    group.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.textHeading,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    peopleCount(group.memberCount),
                    style: const TextStyle(
                      color: AppColors.textHint,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              size: 24,
              color: AppColors.textHint,
            ),
          ],
        ),
      ),
    );
  }
}

/// Card art, name, bank and the friends who hold it.
class _CardTile extends StatelessWidget {
  const _CardTile({
    required this.item,
    required this.youToo,
    required this.onTap,
  });

  final CircleCard item;
  final bool youToo; // the user has this card too
  final VoidCallback onTap;

  static const double _padding = 10;

  /// Tile height for a tile [width] wide: the art keeps the card ratio, so
  /// a fixed height overflows on wide phones / large text.
  static double heightFor(double width, TextScaler text) {
    double line(double size) => text.scale(size) * 1.35;
    final art = (width - _padding * 2) / CardArt.ratio;
    return _padding * 2 +
        art +
        10 + // art -> name
        line(15) + // name
        line(13) + // bank
        8 + // bank -> friends
        math.max(_AvatarStack._size, line(13)); // friends row
  }

  @override
  Widget build(BuildContext context) {
    final CreditCard card = item.card;
    final n = item.holders.length;
    return Material(
      color: AppColors.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: AppColors.borderColor),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(_padding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              LayoutBuilder(
                builder: (_, c) => Stack(
                  children: [
                    CardArt.of(card, width: c.maxWidth),
                    if (youToo)
                      Positioned(
                        top: 6,
                        right: 6,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.scrim.withAlpha(150),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Text(
                            AppStrings.youToo,
                            style: TextStyle(
                              color: AppColors.onColor,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Text(
                card.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.textHeading,
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                card.bank,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: AppColors.textHint, fontSize: 13),
              ),
              const Spacer(),
              Row(
                children: [
                  _AvatarStack(friends: item.holders),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      n == 1
                          ? item.holders.first.firstName
                          : '$n ${AppStrings.friends}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Up to 3 overlapping avatars.
class _AvatarStack extends StatelessWidget {
  const _AvatarStack({required this.friends});

  final List<CircleFriend> friends;

  static const double _size = 24;
  static const double _step = 15;

  @override
  Widget build(BuildContext context) {
    final shown = friends.take(3).toList();
    return SizedBox(
      width: _size + (shown.length - 1) * _step,
      height: _size,
      child: Stack(
        children: [
          for (var i = 0; i < shown.length; i++)
            Positioned(
              left: i * _step,
              child: PersonAvatar(
                initials: shown[i].initials,
                color: shown[i].color,
                photoUrl: shown[i].photoUrl,
                size: _size,
                borderColor: AppColors.surface,
              ),
            ),
        ],
      ),
    );
  }
}

/// Blue rounded-square "+" (new group).
class _AddButton extends StatelessWidget {
  const _AddButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.buttonPrimary.withAlpha(90),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Material(
        color: AppColors.buttonPrimary,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: const SizedBox.square(
            dimension: 60,
            child: Icon(Icons.add_rounded, size: 32, color: AppColors.onColor),
          ),
        ),
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(), // pull to refresh
      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 60),
      children: [
        Text(
          text,
          textAlign: TextAlign.center,
          style: const TextStyle(color: AppColors.textHint, fontSize: 14),
        ),
      ],
    );
  }
}
