import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/app_colors.dart' show AppColors;
import '../../../app/app_dimens.dart' show AppDimens;
import '../../../app/app_strings.dart' show AppStrings;
import '../../../shared/card_art.dart' show CardArt;
import '../../../shared/list_group.dart' show ListGroup;
import '../../../shared/page_header.dart' show HeaderIconButton, PageHeader;
import '../../../shared/search_field.dart' show SearchField;
import '../../../shared/segmented_tabs.dart' show SegmentedTabs;
import '../../cards/models/credit_card.dart';
import '../../cards/provider/cards_provider.dart';
import '../models/circle_card.dart';
import '../models/circle_person.dart';
import '../provider/circle_provider.dart';
import '../widgets/circle_sheets.dart';
import '../widgets/person_row.dart' show PersonAvatar;

enum _CircleTab { friends, cards }

/// "Your circle": friends the user follows and the cards they share.
/// Person icon -> Your people (requests, followers). "+" -> Build circle.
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
  void _openFriend(CircleFriend f) => context.push('/friend/${f.id}', extra: f);

  @override
  Widget build(BuildContext context) {
    final circle = ref.watch(circleProvider);
    final wallet = ref.watch(cardsProvider).myCards;
    final q = _query.trim().toLowerCase();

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
      body = friends.isEmpty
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
          : GridView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(
                AppDimens.screenPadding,
                0,
                AppDimens.screenPadding,
                110,
              ),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                mainAxisExtent: 190,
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
            );
    }

    return Scaffold(
      floatingActionButton: _AddButton(onTap: () => _open('/build-circle')),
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
                    trailing: HeaderIconButton(
                      icon: Icons.person_add_alt_outlined,
                      tooltip: AppStrings.yourPeople,
                      onTap: () => _open('/your-people'),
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
              child: RefreshIndicator(
                onRefresh: ref.read(circleProvider.notifier).load,
                child: body,
              ),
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
    final n = friend.cards.length;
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
                    '$n ${n == 1 ? AppStrings.cardOne : AppStrings.cardMany}',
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
          padding: const EdgeInsets.all(10),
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
                      '$n ${n == 1 ? AppStrings.friend : AppStrings.friends}',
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

/// Blue rounded-square "+" (add friends).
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
