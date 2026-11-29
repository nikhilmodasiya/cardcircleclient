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
    required this.onEdit,
    required this.onRemove,
  });

  final CreditCard card;
  final VoidCallback onEdit;
  final VoidCallback onRemove;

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
                const SizedBox(height: 8),
                _NetworkChip(card: card, onTap: onEdit),
              ],
            ),
          ),
          IconButton(
            onPressed: onRemove,
            tooltip: MaterialLocalizations.of(context).deleteButtonTooltip,
            style: IconButton.styleFrom(
              backgroundColor: AppColors.greyChip,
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
                  Icon(
                    Icons.check_rounded,
                    size: 16,
                    color: AppColors.colorGreen,
                  ),
                  SizedBox(width: 4),
                  Text(
                    AppStrings.added,
                    style: TextStyle(
                      color: AppColors.colorGreen,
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
                  backgroundColor: AppColors.primaryColor,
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
      color: AppColors.colorBlack,
      fontSize: 16,
      fontWeight: FontWeight.w700,
    ),
  );
}

/// Grey "VISA Classic ✎" chip. Tap to change network / variant.
class _NetworkChip extends StatelessWidget {
  const _NetworkChip({required this.card, required this.onTap});

  final CreditCard card;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.greyChip,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 4, 4, 4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                card.network.label,
                style: const TextStyle(
                  color: AppColors.colorBlack,
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                  fontStyle: FontStyle.italic,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                card.variant,
                style: const TextStyle(
                  color: AppColors.colorBlack,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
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
          ),
        ),
      ),
    );
  }
}
