import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/app_colors.dart' show AppColors;
import '../../../app/app_strings.dart' show AppStrings;
import '../../../core/utils/message_utils.dart' show MessageUtils;
import '../../../shared/card_art.dart' show CardArt;
import '../../../shared/search_field.dart' show SearchField;
import '../../../shared/app_network_image.dart' show AppNetworkImage;
import '../models/store.dart';
import '../provider/best_card_provider.dart';
import 'home_section_title.dart';

/// "Best card for the bill": search + scan button + popular stores.
class BestCardSection extends ConsumerWidget {
  const BestCardSection({super.key, this.searchFocus});

  final FocusNode? searchFocus; // "Try it on a bill" focuses the search

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(bestCardProvider);
    final notifier = ref.read(bestCardProvider.notifier);
    final matches = state.matches;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const HomeSectionTitle(AppStrings.bestCardForTheBill),
        Container(
          decoration: BoxDecoration(
            color: AppColors.colorWhite,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.borderColor),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 14, 14, 0),
                child: Row(
                  children: [
                    Expanded(
                      child: SearchField(
                        hint: AppStrings.whereIsTheBill,
                        focusNode: searchFocus,
                        onChanged: notifier.search,
                        fillColor: AppColors.searchFill,
                        showBorder: false,
                        height: 50,
                        radius: 16,
                        iconColor: AppColors.primaryColor,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Material(
                      color: AppColors.primaryColor,
                      borderRadius: BorderRadius.circular(16),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        // TODO: scan a bill / QR when the scanner is ready.
                        onTap: () => MessageUtils().showSnackbar(
                          AppStrings.scanBillSoon,
                        ),
                        child: const SizedBox.square(
                          dimension: 50,
                          child: Icon(
                            Icons.qr_code_scanner_rounded,
                            size: 22,
                            color: AppColors.colorWhite,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 6),
                child: Text(
                  state.isSearching
                      ? AppStrings.searchResults
                      : AppStrings.popularStores,
                  style: const TextStyle(
                    color: AppColors.textHint,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (matches.isEmpty && state.isLoading)
                const Padding(
                  padding: EdgeInsets.fromLTRB(16, 8, 16, 22),
                  child: Center(
                    child: SizedBox.square(
                      dimension: 22,
                      child: CircularProgressIndicator(strokeWidth: 2.5),
                    ),
                  ),
                )
              else if (matches.isEmpty)
                const Padding(
                  padding: EdgeInsets.fromLTRB(16, 4, 16, 18),
                  child: Text(
                    AppStrings.noStoresFound,
                    style: TextStyle(color: AppColors.textHint, fontSize: 14),
                  ),
                ),
              for (var i = 0; i < matches.length; i++) ...[
                if (i > 0)
                  const Divider(
                    height: 1,
                    thickness: 1,
                    color: AppColors.dividerColor,
                  ),
                _StoreRow(match: matches[i]),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _StoreRow extends StatelessWidget {
  const _StoreRow({required this.match});

  final StoreMatch match;

  @override
  Widget build(BuildContext context) {
    final store = match.store;
    final card = match.card;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Row(
        children: [
          _StoreLogo(store: store),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  store.name,
                  style: const TextStyle(
                    color: AppColors.colorBlack,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  store.category,
                  style: const TextStyle(
                    color: AppColors.textHint,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          if (card != null) ...[
            CardArt.of(card, width: 40),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${_percent(match.rate)}% ${AppStrings.back}',
                  style: const TextStyle(
                    color: AppColors.cashbackGreen,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  card.name,
                  style: const TextStyle(
                    color: AppColors.textHint,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  /// 6.0 -> "6", 1.25 -> "1.3".
  static String _percent(double v) =>
      v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(1);
}

/// Store logo from the server, or the letter tile while loading / broken.
class _StoreLogo extends StatelessWidget {
  const _StoreLogo({required this.store});

  final Store store;

  static const double _size = 40;

  @override
  Widget build(BuildContext context) {
    final tile = Container(
      width: _size,
      height: _size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: store.color,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        store.logoText,
        style: const TextStyle(
          color: AppColors.colorWhite,
          fontSize: 17,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
    if (store.logoUrl == null) return tile;
    return AppNetworkImage(
      url: store.logoUrl,
      width: _size,
      height: _size,
      borderRadius: 10,
      placeholder: tile,
      errorWidget: tile,
    );
  }
}
