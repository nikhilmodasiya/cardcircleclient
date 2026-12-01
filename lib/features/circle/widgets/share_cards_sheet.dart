import 'package:flutter/material.dart';

import '../../../app/app_colors.dart' show AppColors;
import '../../../app/app_strings.dart' show AppStrings;
import '../../../shared/card_art.dart' show CardArt;
import '../../../shared/custom_button.dart' show CustomButton;
import '../../cards/models/credit_card.dart';
import '../models/circle_person.dart';
import 'person_row.dart' show PersonAvatar;

/// What the user chose in [showShareCardsSheet].
class ShareCardsChoice {
  const ShareCardsChoice.share(this.cardIds) : declined = false;
  const ShareCardsChoice.decline() : cardIds = const [], declined = true;

  final List<String> cardIds; // wallet card ids they will see
  final bool declined; // "Decline request" (approve mode only)
}

/// Pick which of the user's cards [person] sees.
/// - [approving] true: "Approve Rohan's request" (every card starts picked,
///   "Approve & share N cards", "Decline request").
/// - false: "Change what Rohan sees" ([picked] = what they see now, "Save").
/// null when dismissed.
Future<ShareCardsChoice?> showShareCardsSheet(
  BuildContext context, {
  required CirclePerson person,
  required List<CreditCard> cards,
  required bool approving,
  Iterable<String>? picked,
}) {
  return showModalBottomSheet<ShareCardsChoice>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    backgroundColor: AppColors.backgroundColor,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (_) => _ShareCardsSheet(
      person: person,
      cards: cards,
      approving: approving,
      initial: picked,
    ),
  );
}

class _ShareCardsSheet extends StatefulWidget {
  const _ShareCardsSheet({
    required this.person,
    required this.cards,
    required this.approving,
    required this.initial,
  });

  final CirclePerson person;
  final List<CreditCard> cards;
  final bool approving;
  final Iterable<String>? initial; // null -> all picked

  @override
  State<_ShareCardsSheet> createState() => _ShareCardsSheetState();
}

class _ShareCardsSheetState extends State<_ShareCardsSheet> {
  late final Set<String> _picked = {
    for (final c in widget.cards)
      if (widget.initial?.contains(c.id) ?? true) c.id,
  };

  bool get _allPicked => _picked.length == widget.cards.length;

  void _toggle(String id) => setState(
    () => _picked.contains(id) ? _picked.remove(id) : _picked.add(id),
  );

  void _toggleAll() => setState(() {
    if (_allPicked) {
      _picked.clear();
    } else {
      _picked.addAll(widget.cards.map((c) => c.id));
    }
  });

  /// Picked ids in wallet order.
  List<String> get _ids => [
    for (final c in widget.cards)
      if (_picked.contains(c.id)) c.id,
  ];

  @override
  Widget build(BuildContext context) {
    final person = widget.person;
    final name = person.firstName;
    final n = _picked.length;
    final cards = widget.cards;

    final String button;
    if (!widget.approving) {
      button = AppStrings.save;
    } else if (n == 0) {
      button = AppStrings.approveWithoutCards;
    } else {
      button =
          '${AppStrings.approveAndShare} $n '
          '${n == 1 ? AppStrings.cardOne : AppStrings.cardMany}';
    }

    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.85,
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _SquareAvatar(person: person),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.approving
                              ? '${AppStrings.approveRequestOf} $name'
                                    '${AppStrings.requestSuffix}'
                              : '${AppStrings.changeWhatSees}$name'
                                    '${AppStrings.sees}',
                          style: const TextStyle(
                            color: AppColors.textHeading,
                            fontSize: 20,
                            height: 1.2,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          widget.approving
                              ? '${AppStrings.pickCardsBodyA}$name'
                                    '${AppStrings.pickCardsBodyB}'
                              : '$name${AppStrings.onlySeesBodyB}',
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 14,
                            height: 1.35,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 22),
              if (cards.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Text(
                    AppStrings.noCardsToShare,
                    style: TextStyle(color: AppColors.textHint, fontSize: 14),
                  ),
                )
              else ...[
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${AppStrings.yourCardsLabel} · $n ${AppStrings.of} '
                        '${cards.length} ${AppStrings.visible}',
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: _toggleAll,
                      child: Text(
                        _allPicked ? AppStrings.hideAll : AppStrings.showAll,
                        style: const TextStyle(
                          color: AppColors.textLink,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: cards.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (_, i) => _CardOption(
                      card: cards[i],
                      picked: _picked.contains(cards[i].id),
                      onTap: () => _toggle(cards[i].id),
                    ),
                  ),
                ),
              ],
              CustomButton(
                text: button,
                cMargin: const EdgeInsets.only(top: 20),
                borderRadius: 16,
                action: () =>
                    Navigator.of(context).pop(ShareCardsChoice.share(_ids)),
              ),
              if (widget.approving)
                TextButton(
                  onPressed: () =>
                      Navigator.of(context)
                          .pop(const ShareCardsChoice.decline()),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.destructiveText,
                  ),
                  child: const Text(
                    AppStrings.declineRequest,
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                  ),
                )
              else
                const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }
}

/// White card row; blue border + blue tick when picked.
class _CardOption extends StatelessWidget {
  const _CardOption({
    required this.card,
    required this.picked,
    required this.onTap,
  });

  final CreditCard card;
  final bool picked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: picked ? AppColors.primaryColor : AppColors.borderColor,
          width: picked ? 1.5 : 1,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
          child: Row(
            children: [
              CardArt.of(card, width: 50),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      card.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textHeading,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      card.bank,
                      style: const TextStyle(
                        color: AppColors.textHint,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: picked ? AppColors.primaryColor : AppColors.surface,
                  borderRadius: BorderRadius.circular(7),
                  border: Border.all(
                    color: picked
                        ? AppColors.primaryColor
                        : AppColors.borderColor,
                    width: 1.5,
                  ),
                ),
                child: picked
                    ? const Icon(
                        Icons.check_rounded,
                        size: 16,
                        color: AppColors.onColor,
                      )
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SquareAvatar extends StatelessWidget {
  const _SquareAvatar({required this.person});

  final CirclePerson person;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox.square(
        dimension: 46,
        child: person.photoUrl != null
            ? PersonAvatar(
                initials: person.initials,
                color: person.color,
                photoUrl: person.photoUrl,
                size: 46,
              )
            : ColoredBox(
                color: person.color,
                child: Center(
                  child: Text(
                    person.initials,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}

// ---------------- "Rohan now follows you" ----------------

/// What the user tapped on [showApprovedSheet].
enum ApprovedAction { done, changeCards }

/// After approving: who sees what, "Follow back" (when the user does not
/// follow them yet) and "Change what Rohan sees".
/// [onFollowBack] sends the request; returns the new status, null on error.
Future<ApprovedAction> showApprovedSheet(
  BuildContext context, {
  required CirclePerson person,
  required List<CreditCard> shared,
  required int totalCards,
  required Future<FollowStatus?> Function() onFollowBack,
}) async {
  final action = await showModalBottomSheet<ApprovedAction>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    backgroundColor: AppColors.backgroundColor,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (_) => _ApprovedSheet(
      person: person,
      shared: shared,
      totalCards: totalCards,
      onFollowBack: onFollowBack,
    ),
  );
  return action ?? ApprovedAction.done;
}

class _ApprovedSheet extends StatefulWidget {
  const _ApprovedSheet({
    required this.person,
    required this.shared,
    required this.totalCards,
    required this.onFollowBack,
  });

  final CirclePerson person;
  final List<CreditCard> shared;
  final int totalCards;
  final Future<FollowStatus?> Function() onFollowBack;

  @override
  State<_ApprovedSheet> createState() => _ApprovedSheetState();
}

class _ApprovedSheetState extends State<_ApprovedSheet> {
  late FollowStatus _status = widget.person.followStatus;
  bool _sending = false;

  Future<void> _followBack() async {
    setState(() => _sending = true);
    final status = await widget.onFollowBack();
    if (!mounted) return;
    setState(() {
      _sending = false;
      if (status != null) _status = status;
    });
  }

  @override
  Widget build(BuildContext context) {
    final name = widget.person.firstName;
    const body = TextStyle(
      color: AppColors.textPrimary,
      fontSize: 14,
      height: 1.4,
    );

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 72,
                height: 72,
                decoration: const BoxDecoration(
                  color: AppColors.success,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_rounded,
                  size: 40,
                  color: AppColors.onColor,
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              '$name${AppStrings.nowFollowsYou}',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.textHeading,
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 6),
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(text: '$name${AppStrings.canSee}'),
                  TextSpan(
                    text:
                        '${widget.shared.length} ${AppStrings.of} '
                        '${widget.totalCards}',
                    style: const TextStyle(
                      color: AppColors.textHeading,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const TextSpan(text: AppStrings.ofYourCards),
                ],
              ),
              textAlign: TextAlign.center,
              style: body,
            ),
            if (widget.shared.isNotEmpty) ...[
              const SizedBox(height: 20),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final c in widget.shared.take(6))
                    CardArt.of(c, width: 52),
                ],
              ),
            ],
            const SizedBox(height: 22),
            if (_status != FollowStatus.following) _followButton(),
            CustomButton(
              text: AppStrings.done,
              cMargin: const EdgeInsets.only(top: 10),
              borderRadius: 16,
              action: () => Navigator.of(context).pop(ApprovedAction.done),
            ),
            TextButton(
              onPressed: () =>
                  Navigator.of(context).pop(ApprovedAction.changeCards),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.textPrimary,
              ),
              child: Text(
                '${AppStrings.changeWhatSees}$name${AppStrings.sees}',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Light blue: "Follow back", then "✓ Follow request sent".
  Widget _followButton() {
    final sent = _status == FollowStatus.requested;
    return Material(
      color: AppColors.primaryTint,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: sent || _sending ? null : _followBack,
        child: SizedBox(
          height: 52,
          child: Center(
            child: _sending
                ? const SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(strokeWidth: 2.5),
                  )
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        sent
                            ? Icons.check_rounded
                            : Icons.person_add_alt_rounded,
                        size: 18,
                        color: AppColors.textLink,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        sent
                            ? AppStrings.followRequestSent
                            : AppStrings.followBack,
                        style: const TextStyle(
                          color: AppColors.textLink,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
