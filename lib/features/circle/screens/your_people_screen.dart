import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/app_colors.dart' show AppColors;
import '../../../app/app_dimens.dart' show AppDimens;
import '../../../app/app_strings.dart' show AppStrings;
import '../../../shared/action_sheet.dart';
import '../../../shared/confirm_dialog.dart' show showConfirmDialog;
import '../../../shared/list_group.dart' show ListGroup, SectionLabel;
import '../../../shared/page_header.dart' show PageHeader;
import '../../../shared/segmented_tabs.dart' show SegmentedTabs;
import '../../cards/models/credit_card.dart';
import '../../cards/provider/cards_provider.dart';
import '../models/circle_person.dart';
import '../provider/your_people_provider.dart';
import '../widgets/person_row.dart' show PersonAvatar, PillButton;
import '../widgets/share_cards_sheet.dart';

/// "Your people": Following | Followers.
/// Followers shows follow requests (Approve / ✕ with Undo) and, for each
/// follower, how many of the user's cards they see (tap to change).
/// Opened from Home "Review", Your circle (person icon) and Profile stats.
class YourPeopleScreen extends ConsumerStatefulWidget {
  const YourPeopleScreen({super.key, this.initialTab = PeopleTab.followers});

  final PeopleTab initialTab;

  @override
  ConsumerState<YourPeopleScreen> createState() => _YourPeopleScreenState();
}

class _YourPeopleScreenState extends ConsumerState<YourPeopleScreen> {
  YourPeopleNotifier get _notifier => ref.read(yourPeopleProvider.notifier);

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) _notifier.selectTab(widget.initialTab);
    });
  }

  List<CreditCard> get _myCards => ref.read(cardsProvider).myCards;

  /// Pick cards -> POST accept with their card ids -> "Rohan now follows
  /// you" (Follow back / Change what Rohan sees).
  Future<void> _approve(FollowRequest r) async {
    final cards = _myCards;
    final choice = await showShareCardsSheet(
      context,
      person: r.user,
      cards: cards,
      approving: true,
    );
    if (choice == null || !mounted) return;
    if (choice.declined) return _notifier.decline(r.user.id);

    final ok = await _notifier.approve(r, choice.cardIds);
    if (!ok || !mounted) return;
    final action = await showApprovedSheet(
      context,
      person: r.user,
      shared: [
        for (final c in cards)
          if (choice.cardIds.contains(c.id)) c,
      ],
      totalCards: cards.length,
      onFollowBack: () => _notifier.followBack(r.user.id),
    );
    if (action != ApprovedAction.changeCards || !mounted) return;
    final follower = _notifier.followerById(r.user.id);
    if (follower != null) await _changeShared(follower);
  }

  /// GET what they see now, then the picker, then PUT.
  Future<void> _changeShared(Follower f) async {
    final picked = await _notifier.loadSharing(f) ?? f.sharedCardIds;
    if (!mounted) return;
    final choice = await showShareCardsSheet(
      context,
      person: f.user,
      cards: _myCards,
      approving: false,
      picked: picked,
    );
    if (choice != null) await _notifier.updateSharedCards(f, choice.cardIds);
  }

  /// Tap a follower: change what they see, remove them, block them.
  Future<void> _followerMenu(
    Follower f, {
    required int shared,
    required int total,
  }) async {
    final action = await showActionSheet<_PersonAction>(
      context,
      title: f.user.displayName,
      subtitle: [
        if (f.user.username != null) '@${f.user.username}',
        shared == 0
            ? AppStrings.seesNoCards
            : '${AppStrings.seesCardsA}$shared ${AppStrings.of} $total '
                  '${total == 1 ? AppStrings.cardOne : AppStrings.cardMany}',
      ].join(' · '),
      leading: _avatar(f.user),
      actions: [
        SheetAction(
          value: _PersonAction.changeCards,
          label:
              '${AppStrings.changeWhatSees}${f.user.firstName}'
              '${AppStrings.sees}',
          subtitle: AppStrings.changeWhatSeesHint,
          icon: Icons.visibility_outlined,
        ),
        const SheetAction(
          value: _PersonAction.remove,
          label: AppStrings.removeFollower,
          subtitle: AppStrings.removeFollowerHint,
          icon: Icons.person_remove_outlined,
          isDestructive: true,
        ),
        const SheetAction(
          value: _PersonAction.block,
          label: AppStrings.block,
          subtitle: AppStrings.blockHint,
          icon: Icons.block_rounded,
          isDestructive: true,
        ),
      ],
    );
    if (!mounted) return;
    switch (action) {
      case _PersonAction.changeCards:
        await _changeShared(f);
      case _PersonAction.remove:
        final ok = await showConfirmDialog(
          context,
          title: AppStrings.removeFollowerTitle,
          message: AppStrings.removeFollowerBody,
          confirmLabel: AppStrings.remove,
          icon: Icons.person_remove_outlined,
        );
        if (ok) await _notifier.removeFollower(f.user.id);
      case _PersonAction.block:
        await _confirmBlock(f.user.id);
      case _PersonAction.unfollow:
      case null:
    }
  }

  /// Tap someone the user follows: unfollow or block.
  Future<void> _followingMenu(FollowedUser f) async {
    final action = await showActionSheet<_PersonAction>(
      context,
      title: f.user.displayName,
      subtitle: _subtitle(f.user, cards: f.cardCount),
      leading: _avatar(f.user),
      actions: const [
        SheetAction(
          value: _PersonAction.unfollow,
          label: AppStrings.unfollow,
          subtitle: AppStrings.unfollowHint,
          icon: Icons.person_remove_outlined,
        ),
        SheetAction(
          value: _PersonAction.block,
          label: AppStrings.block,
          subtitle: AppStrings.blockHint,
          icon: Icons.block_rounded,
          isDestructive: true,
        ),
      ],
    );
    if (!mounted) return;
    if (action == _PersonAction.unfollow) await _unfollow(f);
    if (action == _PersonAction.block) await _confirmBlock(f.user.id);
  }

  Future<void> _confirmBlock(String userId) async {
    final ok = await showConfirmDialog(
      context,
      title: AppStrings.blockTitle,
      message: AppStrings.blockBody,
      confirmLabel: AppStrings.block,
      icon: Icons.block_rounded,
    );
    if (ok) await _notifier.block(userId);
  }

  Future<void> _unfollow(FollowedUser f) async {
    final ok = await showConfirmDialog(
      context,
      title: AppStrings.unfollowTitle,
      message: AppStrings.unfollowBody,
      confirmLabel: AppStrings.unfollow,
      icon: Icons.person_remove_outlined,
    );
    if (ok) await _notifier.unfollow(f.user.id);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(yourPeopleProvider);
    // Watched so the wallet stays loaded for the "1/2" chips and the sheet.
    final myCards = ref.watch(cardsProvider).myCards;

    final lists = {
      PeopleTab.following: state.following,
      PeopleTab.followers: state.followers,
    };
    final loading = !lists[state.tab]!.isLoaded;

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppDimens.screenPadding,
                8,
                AppDimens.screenPadding,
                16,
              ),
              child: PageHeader(
                title: AppStrings.yourPeople,
                onBack: context.pop,
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimens.screenPadding,
              ),
              child: SegmentedTabs<PeopleTab>(
                values: PeopleTab.values,
                selected: state.tab,
                onSelect: _notifier.selectTab,
                labelOf: (t) {
                  final label = t == PeopleTab.following
                      ? AppStrings.following
                      : AppStrings.followers;
                  final list = lists[t]!;
                  return list.isLoaded ? '$label · ${list.count}' : label;
                },
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: _notifier.loadAll,
                child: NotificationListener<ScrollNotification>(
                  onNotification: (n) {
                    if (n.metrics.extentAfter < 300) _notifier.loadMore();
                    return false;
                  },
                  child: loading
                      ? const Center(child: CircularProgressIndicator())
                      : ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.fromLTRB(
                            AppDimens.screenPadding,
                            20,
                            AppDimens.screenPadding,
                            32,
                          ),
                          children: state.tab == PeopleTab.followers
                              ? _followersTab(state, myCards)
                              : _followingTab(state),
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------- Followers ----------------

  List<Widget> _followersTab(YourPeopleState state, List<CreditCard> myCards) {
    final requests = state.requests.items;
    final followers = state.followers;
    final myIds = {for (final c in myCards) c.id};

    return [
      if (requests.isNotEmpty) ...[
        SectionLabel(
          AppStrings.followRequests,
          trailing: state.waiting > 0
              ? '${state.waiting} ${AppStrings.waiting}'
              : null,
        ),
        ListGroup(
          children: [
            for (final r in requests)
              _requestRow(
                r,
                declined: state.declined.contains(r.user.id),
                busy: state.busy.contains(r.user.id),
              ),
          ],
        ),
        const _Hint(AppStrings.approveHint),
        const SizedBox(height: 14),
      ],
      if (followers.items.isEmpty)
        const _Empty(AppStrings.noFollowersYet)
      else ...[
        const _Hint(AppStrings.eyeHint, bottom: 14),
        ListGroup(
          children: [
            for (final f in followers.items)
              _followerRow(
                f,
                shared: myIds.isEmpty
                    ? f.sharedCardIds.length
                    : f.sharedCardIds.where(myIds.contains).length,
                total: myCards.length,
                busy: state.busy.contains(f.user.id),
              ),
          ],
        ),
        if (followers.hasMore) const _MoreLoader(),
      ],
    ];
  }

  Widget _requestRow(
    FollowRequest r, {
    required bool declined,
    required bool busy,
  }) {
    final user = r.user;
    return _PersonTile(
      key: ValueKey('req-${user.id}'),
      person: user,
      subtitle: declined ? AppStrings.requestDeclined : _subtitle(user),
      faded: declined,
      trailing: [
        if (busy)
          const _Spinner()
        else if (declined)
          TextButton(
            onPressed: () => _notifier.undoDecline(user.id),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.textLink,
              minimumSize: const Size(0, 36),
              padding: const EdgeInsets.symmetric(horizontal: 6),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: const Text(
              AppStrings.undo,
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
            ),
          )
        else ...[
          _RoundIconButton(
            icon: Icons.close_rounded,
            tooltip: AppStrings.decline,
            onTap: () => _notifier.decline(user.id),
          ),
          const SizedBox(width: 10),
          PillButton(
            label: AppStrings.approve,
            filled: true,
            onTap: () => _approve(r),
          ),
        ],
      ],
    );
  }

  Widget _followerRow(
    Follower f, {
    required int shared,
    required int total,
    required bool busy,
  }) {
    final user = f.user;
    return _PersonTile(
      key: ValueKey('fol-${user.id}'),
      onTap: () => _followerMenu(f, shared: shared, total: total),
      person: user,
      subtitle: _subtitle(user),
      trailing: [
        _EyeChip(
          shared: shared,
          total: total,
          onTap: busy ? null : () => _changeShared(f),
        ),
        if (busy) ...[
          const SizedBox(width: 10),
          const _Spinner(),
        ] else if (user.followStatus == FollowStatus.none) ...[
          const SizedBox(width: 10),
          PillButton(
            label: AppStrings.followBack,
            filled: true,
            onTap: () => _notifier.followBack(user.id),
          ),
        ] else if (user.followStatus == FollowStatus.requested) ...[
          const SizedBox(width: 10),
          const PillButton(
            label: AppStrings.requestedButton,
            filled: false,
            onTap: null,
          ),
        ],
      ],
    );
  }

  // ---------------- Following ----------------

  List<Widget> _followingTab(YourPeopleState state) {
    final sent = state.sent.items;
    final following = state.following;

    return [
      if (sent.isNotEmpty) ...[
        SectionLabel(
          AppStrings.requestsYouSent,
          trailing: '${sent.length} ${AppStrings.waiting}',
        ),
        ListGroup(
          children: [
            for (final r in sent)
              _PersonTile(
                key: ValueKey('sent-${r.user.id}'),
                person: r.user,
                subtitle: [
                  if (r.user.username != null) '@${r.user.username}',
                  AppStrings.waitingForApproval,
                ].join(' · '),
                trailing: [
                  if (state.busy.contains(r.user.id))
                    const _Spinner()
                  else
                    PillButton(
                      label: AppStrings.cancel,
                      filled: false,
                      onTap: () => _notifier.cancelSent(r.user.id),
                    ),
                ],
              ),
          ],
        ),
        const _Hint(AppStrings.sentHint),
        const SizedBox(height: 22),
        const SectionLabel(AppStrings.peopleYouFollow),
      ],
      if (following.items.isEmpty)
        const _Empty(AppStrings.notFollowingAnyone)
      else ...[
        ListGroup(
          children: [
            for (final f in following.items)
              _PersonTile(
                key: ValueKey('fing-${f.user.id}'),
                onTap: () => _followingMenu(f),
                person: f.user,
                subtitle: _subtitle(f.user, cards: f.cardCount),
                trailing: [
                  if (state.busy.contains(f.user.id))
                    const _Spinner()
                  else
                    PillButton(
                      label: AppStrings.following,
                      filled: false,
                      onTap: () => _unfollow(f),
                    ),
                ],
              ),
          ],
        ),
        if (following.hasMore) const _MoreLoader(),
      ],
    ];
  }

  /// "@riyaspends · 4 cards" (card count only when known).
  static Widget _avatar(CirclePerson p) => PersonAvatar(
    initials: p.initials,
    color: p.color,
    photoUrl: p.photoUrl,
    size: 48,
  );

  static String _subtitle(CirclePerson p, {int? cards}) {
    final count = cards ?? p.cardCount;
    return [
      if (p.username != null) '@${p.username}',
      if (count != null)
        '$count ${count == 1 ? AppStrings.cardOne : AppStrings.cardMany}',
    ].join(' · ');
  }
}

/// Avatar, name, subtitle and buttons on the right.
class _PersonTile extends StatelessWidget {
  const _PersonTile({
    super.key,
    required this.person,
    required this.subtitle,
    required this.trailing,
    this.faded = false,
    this.onTap,
  });

  final CirclePerson person;
  final String subtitle;
  final List<Widget> trailing;
  final bool faded; // declined request
  final VoidCallback? onTap; // row menu (remove, block ...)

  @override
  Widget build(BuildContext context) {
    final row = Padding(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      child: Row(
        children: [
          PersonAvatar(
            initials: person.initials,
            color: person.color,
            photoUrl: person.photoUrl,
            size: 42,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  person.displayName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: faded ? AppColors.textHint : AppColors.textHeading,
                    fontSize: 16,
                    fontWeight: faded ? FontWeight.w600 : FontWeight.w700,
                  ),
                ),
                if (subtitle.isNotEmpty)
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: faded
                          ? AppColors.textHint.withAlpha(170)
                          : AppColors.textHint,
                      fontSize: 13,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          ...trailing,
        ],
      ),
    );
    return onTap == null ? row : InkWell(onTap: onTap, child: row);
  }
}

enum _PersonAction { changeCards, remove, unfollow, block }

/// "👁 1/2": cards this follower sees / all the user's cards.
/// Green when they see some, grey when none.
class _EyeChip extends StatelessWidget {
  const _EyeChip({
    required this.shared,
    required this.total,
    required this.onTap,
  });

  final int shared;
  final int total;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final on = shared > 0;
    final fg = on ? AppColors.success : AppColors.textHint;
    return Material(
      color: on ? AppColors.successTint : AppColors.surfaceMuted,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          height: 36,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          alignment: Alignment.center,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                on ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                size: 15,
                color: fg,
              ),
              const SizedBox(width: 6),
              Text(
                '$shared/$total',
                style: TextStyle(
                  color: fg,
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Grey round ✕ (decline).
class _RoundIconButton extends StatelessWidget {
  const _RoundIconButton({
    required this.icon,
    required this.onTap,
    required this.tooltip,
  });

  final IconData icon;
  final VoidCallback onTap;
  final String tooltip;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: AppColors.buttonSecondary,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox.square(
            dimension: 36,
            child: Icon(icon, size: 18, color: AppColors.textPrimary),
          ),
        ),
      ),
    );
  }
}

class _Hint extends StatelessWidget {
  const _Hint(this.text, {this.bottom = 0});

  final String text;
  final double bottom;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(2, 12, 2, bottom),
      child: Text(
        text,
        style: const TextStyle(
          color: AppColors.textHint,
          fontSize: 13.5,
          height: 1.45,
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
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48),
      child: Center(
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: const TextStyle(color: AppColors.textHint, fontSize: 14),
        ),
      ),
    );
  }
}

class _Spinner extends StatelessWidget {
  const _Spinner();

  @override
  Widget build(BuildContext context) => const SizedBox.square(
    dimension: 22,
    child: CircularProgressIndicator(strokeWidth: 2.5),
  );
}

class _MoreLoader extends StatelessWidget {
  const _MoreLoader();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.all(16),
    child: Center(child: CircularProgressIndicator()),
  );
}
