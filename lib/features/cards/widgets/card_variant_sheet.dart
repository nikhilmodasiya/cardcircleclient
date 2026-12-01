import 'package:flutter/material.dart';

import '../../../app/app_colors.dart' show AppColors;
import '../../../app/app_strings.dart' show AppStrings;
import '../../../shared/card_art.dart' show CardArt;
import '../../../shared/custom_button.dart' show CustomButton;
import '../models/credit_card.dart';

/// Figma "Network / variant" sheet on Add your cards.
/// Network tabs (Visa | Mastercard | RuPay) come from the card's API
/// [CreditCard.options], grouped by network; the list below shows that
/// network's variants. The first variant of a network is its base variant.
/// Returns the picked option, or null when dismissed.
Future<CardOption?> showCardVariantSheet(
  BuildContext context,
  CreditCard card,
) {
  return showModalBottomSheet<CardOption>(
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
  /// Options grouped by network slug, in API order.
  late final Map<String, List<CardOption>> _byNetwork = () {
    final map = <String, List<CardOption>>{};
    for (final o in widget.card.options) {
      map.putIfAbsent(o.network.slug, () => []).add(o);
    }
    return map;
  }();

  late CardOption _selected =
      widget.card.options.where((o) => o.id == widget.card.id).firstOrNull ??
      widget.card.options.first;

  late String _network = _selected.network.slug;

  List<CardOption> get _variants => _byNetwork[_network] ?? const [];

  /// Switching network selects its base (first) variant.
  void _pickNetwork(String slug) {
    if (slug == _network) return;
    setState(() {
      _network = slug;
      _selected = _variants.first;
    });
  }

  @override
  Widget build(BuildContext context) {
    final card = widget.card;
    final networkLabel = _variants.first.network.label;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CardArt.of(card.withOption(_selected), width: 58),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        card.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textHeading,
                        ),
                      ),
                      Text(
                        card.bank,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            const _Label(AppStrings.cardNetwork),
            _NetworkTabs(
              networks: [
                for (final e in _byNetwork.entries)
                  (e.key, e.value.first.network.label),
              ],
              selected: _network,
              onSelected: _pickNetwork,
            ),
            const SizedBox(height: 18),
            _Label('$networkLabel ${AppStrings.cardVariant}'),
            Flexible(
              child: _VariantList(
                variants: _variants,
                selectedId: _selected.id,
                onSelected: (o) => setState(() => _selected = o),
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              AppStrings.variantHelper,
              style: TextStyle(
                color: AppColors.textHint,
                fontSize: 12,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 18),
            CustomButton(
              cMargin: EdgeInsets.zero,
              borderRadius: 18,
              text: AppStrings.done,
              action: () => Navigator.pop(context, _selected),
            ),
          ],
        ),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(
      text,
      style: const TextStyle(
        color: AppColors.textPrimary,
        fontSize: 14,
        fontWeight: FontWeight.w500,
      ),
    ),
  );
}

/// Grey track with a white pill on the selected network.
class _NetworkTabs extends StatelessWidget {
  const _NetworkTabs({
    required this.networks,
    required this.selected,
    required this.onSelected,
  });

  final List<(String slug, String label)> networks;
  final String selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          for (final (slug, label) in networks)
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onSelected(slug),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  height: 40,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: slug == selected
                        ? AppColors.surface
                        : AppColors.transparent,
                    borderRadius: BorderRadius.circular(11),
                    boxShadow: slug == selected
                        ? [
                            BoxShadow(
                              color: AppColors.shadow.withAlpha(20),
                              blurRadius: 6,
                              offset: const Offset(0, 1),
                            ),
                          ]
                        : null,
                  ),
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: slug == selected
                          ? FontWeight.w700
                          : FontWeight.w600,
                      color: slug == selected
                          ? AppColors.textHeading
                          : AppColors.textHint,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// White box: one row per variant, ✓ on the selected one,
/// "Base variant" under the first.
class _VariantList extends StatelessWidget {
  const _VariantList({
    required this.variants,
    required this.selectedId,
    required this.onSelected,
  });

  final List<CardOption> variants;
  final String selectedId;
  final ValueChanged<CardOption> onSelected;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.borderColor),
      ),
      child: ListView.separated(
        shrinkWrap: true,
        padding: EdgeInsets.zero,
        itemCount: variants.length,
        separatorBuilder: (_, _) => const Divider(
          height: 1,
          thickness: 1,
          color: AppColors.dividerColor,
        ),
        itemBuilder: (_, i) {
          final o = variants[i];
          final selected = o.id == selectedId;
          return InkWell(
            onTap: () => onSelected(o),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          o.network.display,
                          style: const TextStyle(
                            color: AppColors.textHeading,
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (i == 0)
                          const Text(
                            AppStrings.baseVariant,
                            style: TextStyle(
                              color: AppColors.textHint,
                              fontSize: 12,
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (selected)
                    const Icon(
                      Icons.check_circle_rounded,
                      size: 20,
                      color: AppColors.primaryColor,
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
