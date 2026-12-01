import 'package:flutter/material.dart';

import '../../../app/app_colors.dart' show AppColors;
import '../../../app/app_strings.dart' show AppStrings;
import '../../../shared/card_art.dart' show CardArt;
import '../models/circle_card.dart';
import '../models/circle_person.dart';
import 'person_row.dart' show PersonAvatar;

/// Friends who hold a card (tap a card on "Your circle").
/// Tapping a friend closes the sheet and calls [onFriend].
Future<void> showCardHoldersSheet(
  BuildContext context, {
  required CircleCard item,
  required ValueChanged<CircleFriend> onFriend,
}) => _show(
  context,
  header: Row(
    children: [
      CardArt.of(item.card, width: 64),
      const SizedBox(width: 12),
      Expanded(
        child: _Title(title: item.card.name, subtitle: item.card.bank),
      ),
    ],
  ),
  rows: [
    for (final f in item.holders)
      _Row(
        leading: PersonAvatar(
          initials: f.initials,
          color: f.color,
          photoUrl: f.photoUrl,
        ),
        title: f.name,
        subtitle: _cards(f.cards.length),
        onTap: () {
          Navigator.of(context).pop();
          onFriend(f);
        },
      ),
  ],
);

String _cards(int n) =>
    '$n ${n == 1 ? AppStrings.cardOne : AppStrings.cardMany}';

Future<void> _show(
  BuildContext context, {
  required Widget header,
  required List<Widget> rows,
}) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    backgroundColor: AppColors.backgroundColor,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (context) => SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.7,
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              header,
              const SizedBox(height: 16),
              Flexible(child: ListView(shrinkWrap: true, children: rows)),
            ],
          ),
        ),
      ),
    ),
  );
}

class _Title extends StatelessWidget {
  const _Title({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: AppColors.textHeading,
            fontSize: 20,
            fontWeight: FontWeight.w800,
          ),
        ),
        Text(
          subtitle,
          style: const TextStyle(color: AppColors.textHint, fontSize: 14),
        ),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.leading,
    required this.title,
    required this.subtitle,
    this.onTap,
  });

  final Widget leading;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            leading,
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.textHeading,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: AppColors.textHint,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            if (onTap != null)
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.textHint,
              ),
          ],
        ),
      ),
    );
  }
}
