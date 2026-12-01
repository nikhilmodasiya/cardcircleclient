import 'package:flutter/material.dart';

import '../../../app/app_colors.dart' show AppColors;
import '../../../app/app_strings.dart' show AppStrings;
import '../../../shared/card_art.dart' show CardArt;
import '../models/credit_card.dart';

/// Row in "Your cards": art, name, bank · source, network chip, ✕.
class MyCardRow extends StatelessWidget {
  const MyCardRow({
    super.key,
    required this.card,
    required this.onRemove,
    this.onEdit,
  });

  final CreditCard card;
  final VoidCallback onRemove;
  final VoidCallback? onEdit; // null = network chip can't be changed

  @override
  Widget build(BuildContext context) {
    final source = card.source == CardSource.gmail
        ? AppStrings.foundInGmail
        : AppStrings.addedByYou;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 10, 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: CardArt.of(card, width: 46),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Name(card.name),
                const SizedBox(height: 2),
                Text(
                  '${card.bank} · $source',
                  style: const TextStyle(
                    color: AppColors.textHint,
                    fontSize: 13,
                  ),
                ),
                if (card.networkLabel.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  _NetworkChip(
                    card: card,
                    onTap: card.canChangeNetwork ? onEdit : null,
                  ),
                ],
              ],
            ),
          ),
          IconButton(
            onPressed: onRemove,
            tooltip: MaterialLocalizations.of(context).deleteButtonTooltip,
            style: IconButton.styleFrom(
              backgroundColor: AppColors.surfaceMuted,
              minimumSize: const Size.square(28),
              fixedSize: const Size.square(28),
              padding: EdgeInsets.zero,
            ),
            icon: const Icon(
              Icons.close_rounded,
              size: 16,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

/// Search result: art, name, bank and an "Add" / "Added" button.
class CardResultRow extends StatelessWidget {
  const CardResultRow({
    super.key,
    required this.card,
    required this.isAdded,
    required this.onAdd,
  });

  final CreditCard card;
  final bool isAdded;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: isAdded ? null : onAdd,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
        child: Row(
          children: [
            CardArt.of(card, width: 46),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _Name(card.name),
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
            if (isAdded)
              const Row(
                children: [
                  Icon(Icons.check_rounded, size: 16, color: AppColors.success),
                  SizedBox(width: 4),
                  Text(
                    AppStrings.added,
                    style: TextStyle(
                      color: AppColors.success,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              )
            else
              FilledButton.icon(
                onPressed: onAdd,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.buttonPrimary,
                  foregroundColor: AppColors.buttonPrimaryText,
                  minimumSize: const Size(0, 34),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                icon: const Icon(Icons.add_rounded, size: 16),
                label: const Text(
                  AppStrings.add,
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Name extends StatelessWidget {
  const _Name(this.name);
  final String name;

  @override
  Widget build(BuildContext context) => Text(
    name,
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
    style: const TextStyle(
      color: AppColors.textHeading,
      fontSize: 16,
      fontWeight: FontWeight.w700,
    ),
  );
}

/// Grey "Visa Signature ✎" chip. Tap to change the network / tier
/// (only when the card has more than one; otherwise no ✎ and no tap).
class _NetworkChip extends StatelessWidget {
  const _NetworkChip({required this.card, this.onTap});

  final CreditCard card;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surfaceMuted,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.fromLTRB(8, 4, onTap == null ? 8 : 4, 4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                card.networkLabel,
                style: const TextStyle(
                  color: AppColors.textHeading,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (onTap != null) ...[
                const SizedBox(width: 8),
                Container(
                  width: 22,
                  height: 18,
                  decoration: BoxDecoration(
                    color: AppColors.primaryTint,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Icon(
                    Icons.edit_outlined,
                    size: 12,
                    color: AppColors.primaryColor,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
