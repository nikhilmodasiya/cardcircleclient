import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/app_colors.dart' show AppColors;
import '../../../app/app_dimens.dart' show AppDimens;
import '../../../app/app_strings.dart' show AppStrings;
import '../../../shared/card_art.dart' show CardArt;
import '../../circle/widgets/card_audience_sheet.dart';
import '../../../shared/confirm_dialog.dart' show showConfirmDialog;
import '../../../shared/custom_button.dart' show CustomButton;
import '../models/credit_card.dart';
import '../provider/cards_provider.dart';

/// Figma "Cards" tab: the user's cards as a swipeable carousel (artwork
/// from the API), page dots, and the details of the card in front.
/// "+" in the header (DashboardAppBar) opens Add your cards.
class CardsScreen extends ConsumerStatefulWidget {
  const CardsScreen({super.key});

  @override
  ConsumerState<CardsScreen> createState() => _CardsScreenState();
}

class _CardsScreenState extends ConsumerState<CardsScreen> {
  int _index = 0; // card in front

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(cardsProvider);
    final cards = state.myCards;

    if (state.isLoading && cards.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    // Cards removed -> keep the index in range.
    final index = cards.isEmpty ? 0 : _index.clamp(0, cards.length - 1);
    // Room for the floating tab bar.
    final bottom = MediaQuery.paddingOf(context).bottom + 62 + 32;

    return RefreshIndicator(
      onRefresh: ref.read(cardsProvider.notifier).load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(0, 12, 0, bottom),
        children: cards.isEmpty
            ? [const _EmptyCards()]
            : [
                _CardCarousel(
                  cards: cards,
                  onPageChanged: (i) => setState(() => _index = i),
                ),
                const SizedBox(height: 14),
                _PageDots(count: cards.length, index: index),
                const SizedBox(height: 20),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDimens.screenPadding,
                  ),
                  child: Column(
                    children: [
                      _CardDetails(
                        card: cards[index],
                        onRemove: () => _remove(cards[index]),
                      ),
                      const SizedBox(height: 12),
                      _WhoSeesButton(
                        onTap: () =>
                            showCardAudienceSheet(context, cards[index]),
                      ),
                    ],
                  ),
                ),
              ],
      ),
    );
  }

  Future<void> _remove(CreditCard card) async {
    final ok = await showConfirmDialog(
      context,
      title: AppStrings.removeCard,
      message: '${card.name} · ${card.bank}\n${AppStrings.removeCardMessage}',
      confirmLabel: AppStrings.remove,
      icon: Icons.credit_card_off_outlined,
    );
    if (ok) await ref.read(cardsProvider.notifier).removeCard(card.id);
  }
}

/// Big cards, next one peeking in on the right.
class _CardCarousel extends StatefulWidget {
  const _CardCarousel({required this.cards, required this.onPageChanged});

  final List<CreditCard> cards;
  final ValueChanged<int> onPageChanged;

  @override
  State<_CardCarousel> createState() => _CardCarouselState();
}

class _CardCarouselState extends State<_CardCarousel> {
  static const double _peek = 50; // visible part of the next card
  static const double _gap = 14;

  PageController? _controller;

  /// Same controller across rebuilds; a new one only when the width changes
  /// (rotation), keeping the current page.
  PageController _controllerFor(double fraction) {
    final old = _controller;
    if (old != null && old.viewportFraction == fraction) return old;
    final page = old != null && old.hasClients ? old.page?.round() ?? 0 : 0;
    old?.dispose();
    return _controller = PageController(
      viewportFraction: fraction,
      initialPage: page,
    );
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // PageView starts after the left padding, so it is this wide.
        final viewport = constraints.maxWidth - AppDimens.screenPadding;
        final cardW = viewport - _peek - _gap;
        return Padding(
          padding: const EdgeInsets.only(left: AppDimens.screenPadding),
          child: SizedBox(
            // + room for the shadow under the card.
            height: cardW / CardArt.ratio + 16,
            child: PageView.builder(
              controller: _controllerFor((cardW + _gap) / viewport),
              padEnds: false,
              clipBehavior: Clip.none,
              itemCount: widget.cards.length,
              onPageChanged: widget.onPageChanged,
              itemBuilder: (_, i) => Align(
                alignment: Alignment.topLeft,
                child: _BigCard(card: widget.cards[i], width: cardW),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Card artwork. Generic artwork (bank card without the card name) and
/// drawn cards get the bank + card name written on top.
class _BigCard extends StatelessWidget {
  const _BigCard({required this.card, required this.width});

  final CreditCard card;
  final double width;

  @override
  Widget build(BuildContext context) {
    final showLabels = card.imageUrl == null || !card.imageIsCardSpecific;
    return Stack(
      children: [
        CardArt.of(card, width: width, showShadow: true),
        if (showLabels)
          Positioned(
            left: width * 0.06,
            right: width * 0.06,
            top: width * 0.06,
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    card.bank.toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: _labelStyle(13, FontWeight.w700, spacing: 1.2),
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    card.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: _labelStyle(16, FontWeight.w600, italic: true),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  TextStyle _labelStyle(
    double size,
    FontWeight weight, {
    double spacing = 0,
    bool italic = false,
  }) => TextStyle(
    color: AppColors.onColor,
    fontSize: size,
    fontWeight: weight,
    letterSpacing: spacing,
    fontStyle: italic ? FontStyle.italic : FontStyle.normal,
    shadows: [Shadow(color: AppColors.shadow.withAlpha(90), blurRadius: 4)],
  );
}

/// ━ • • •  (active page is a wider pill).
class _PageDots extends StatelessWidget {
  const _PageDots({required this.count, required this.index});

  final int count;
  final int index;

  @override
  Widget build(BuildContext context) {
    if (count < 2) return const SizedBox.shrink();
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < count; i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            margin: const EdgeInsets.symmetric(horizontal: 3),
            width: i == index ? 20 : 6,
            height: 6,
            decoration: BoxDecoration(
              color: i == index ? AppColors.textHeading : AppColors.borderColor,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
      ],
    );
  }
}

/// White box under the carousel: name, "HDFC Bank · Visa Infinite",
/// card type and a remove button.
class _CardDetails extends StatelessWidget {
  const _CardDetails({required this.card, required this.onRemove});

  final CreditCard card;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final subtitle = [
      card.bank,
      if (card.networkLabel.isNotEmpty) card.networkLabel,
    ].join(' · ');
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 8, 16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.borderColor),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  card.name,
                  style: const TextStyle(
                    color: AppColors.textHeading,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: AppColors.textHint,
                    fontSize: 13,
                  ),
                ),
                if (card.cardType != null) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceMuted,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      card.cardType!,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          IconButton(
            onPressed: onRemove,
            tooltip: AppStrings.removeCard,
            icon: const Icon(
              Icons.delete_outline_rounded,
              color: AppColors.textHint,
            ),
          ),
        ],
      ),
    );
  }
}

/// "👁 Who sees this card ›" under the card details.
class _WhoSeesButton extends StatelessWidget {
  const _WhoSeesButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: AppColors.borderColor),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: const Padding(
          padding: EdgeInsets.fromLTRB(16, 14, 12, 14),
          child: Row(
            children: [
              Icon(
                Icons.visibility_outlined,
                size: 20,
                color: AppColors.primaryColor,
              ),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  AppStrings.whoSeesThisCard,
                  style: TextStyle(
                    color: AppColors.textHeading,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: AppColors.textHint),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyCards extends StatelessWidget {
  const _EmptyCards();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimens.screenPadding,
        vertical: 40,
      ),
      child: Column(
        children: [
          const Text(
            AppStrings.noCardsYet,
            style: TextStyle(color: AppColors.textHint, fontSize: 14),
          ),
          const SizedBox(height: 20),
          CustomButton(
            cMargin: EdgeInsets.zero,
            borderRadius: 18,
            text: AppStrings.addCards,
            icon: Icons.add_rounded,
            action: () => context.push('/add-cards'),
          ),
        ],
      ),
    );
  }
}
