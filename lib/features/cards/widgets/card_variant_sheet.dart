import 'package:flutter/material.dart';

import '../../../app/app_colors.dart' show AppColors;
import '../../../app/app_strings.dart' show AppStrings;
import '../../../shared/card_art.dart' show CardArt;
import '../../../shared/custom_button.dart' show CustomButton;
import '../models/credit_card.dart';

/// Pick the network + variant of a card. Returns null when dismissed.
Future<(CardNetwork, String)?> showCardVariantSheet(
  BuildContext context,
  CreditCard card,
) {
  return showModalBottomSheet<(CardNetwork, String)>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    backgroundColor: AppColors.backgroundColor,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (_) => _CardVariantSheet(card: card),
  );
}

class _CardVariantSheet extends StatefulWidget {
  const _CardVariantSheet({required this.card});
  final CreditCard card;

  @override
  State<_CardVariantSheet> createState() => _CardVariantSheetState();
}

class _CardVariantSheetState extends State<_CardVariantSheet> {
  late CardNetwork _network = widget.card.network;
  late String _variant = widget.card.variant;

  @override
  Widget build(BuildContext context) {
    final card = widget.card;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CardArt.of(card, width: 60),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        card.name,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: AppColors.colorBlack,
                        ),
                      ),
                      Text(
                        card.bank,
                        style: const TextStyle(
                          color: AppColors.textHint,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _label(AppStrings.cardNetwork),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final n in CardNetwork.values)
                  _choice(n.label, n == _network, () {
                    setState(() => _network = n);
                  }),
              ],
            ),
            const SizedBox(height: 18),
            _label(AppStrings.cardVariant),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final v in card.variants)
                  _choice(v, v == _variant, () {
                    setState(() => _variant = v);
                  }),
              ],
            ),
            const SizedBox(height: 24),
            CustomButton(
              cMargin: EdgeInsets.zero,
              borderRadius: 18,
              text: AppStrings.save,
              action: () => Navigator.pop(context, (_network, _variant)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _label(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Text(
      text,
      style: const TextStyle(
        color: AppColors.textHint,
        fontSize: 13,
        fontWeight: FontWeight.w600,
      ),
    ),
  );

  Widget _choice(String label, bool selected, VoidCallback onTap) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      showCheckmark: false,
      backgroundColor: AppColors.colorWhite,
      selectedColor: AppColors.primaryColor,
      side: BorderSide(
        color: selected ? AppColors.primaryColor : AppColors.borderColor,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      labelStyle: TextStyle(
        color: selected ? AppColors.colorWhite : AppColors.textPrimary,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}
