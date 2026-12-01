import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/app_colors.dart' show AppColors;
import '../../../app/app_dimens.dart' show AppDimens;
import '../../../app/app_strings.dart' show AppStrings;
import '../../../shared/custom_button.dart' show CustomButton;
import '../../../shared/list_group.dart';
import '../../../shared/search_field.dart' show SearchField;
import '../models/credit_card.dart';
import '../provider/add_cards_provider.dart';
import '../widgets/card_rows.dart';
import '../widgets/card_variant_sheet.dart';
import '../widgets/did_you_know_carousel.dart';
import '../widgets/gmail_consent_sheet.dart';
import '../widgets/gmail_status_tiles.dart';

/// Figma "Add your cards" (Home -> Step 1).
/// States: empty -> Gmail sheet -> reading inbox -> cards found.
class AddCardsScreen extends ConsumerStatefulWidget {
  const AddCardsScreen({super.key});

  @override
  ConsumerState<AddCardsScreen> createState() => _AddCardsScreenState();
}

class _AddCardsScreenState extends ConsumerState<AddCardsScreen> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  AddCardsNotifier get _notifier => ref.read(addCardsProvider.notifier);

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(addCardsProvider);
    final hasCards = state.cards.isNotEmpty;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.fromLTRB(
            AppDimens.screenPadding,
            8,
            AppDimens.screenPadding,
            24,
          ),
          children: [
            SetupHeader(label: AppStrings.setUpCards, onBack: context.pop),
            const SizedBox(height: 22),
            const SetupTitle(
              title: AppStrings.addYourCards,
              subtitle: AppStrings.addCardsSubtitle,
            ),
            const SizedBox(height: 20),
            _gmailSection(state),
            const SizedBox(height: 22),
            if (state.isScanning) ...[
              const DidYouKnowCarousel(),
              const SizedBox(height: 22),
            ],
            SectionLabel(
              state.gmail == GmailStatus.done || hasCards
                  ? AppStrings.missingOneSearch
                  : AppStrings.orSearchAndAdd,
            ),
            SearchField(
              hint: AppStrings.searchBankOrCard,
              controller: _search,
              onChanged: _notifier.search,
            ),
            ..._searchResults(state),
            if (hasCards) ...[
              const SizedBox(height: 22),
              SectionLabel(
                AppStrings.yourCards,
                trailing:
                    '${state.cards.length} ${AppStrings.added.toLowerCase()}',
              ),
              ListGroup(
                children: [
                  for (final card in state.cards)
                    MyCardRow(
                      key: ValueKey(card.id),
                      card: card,
                      onRemove: () => _notifier.removeCard(card.id),
                      onEdit: () => _editCard(card.id),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
      bottomNavigationBar: _BottomActions(
        state: state,
        onDone: () async {
          if (await _notifier.save() && context.mounted) context.pop();
        },
        onNotifyMe: _notifyAndLeave,
        onSkip: context.pop,
      ),
    );
  }

  Widget _gmailSection(AddCardsState state) {
    switch (state.gmail) {
      case GmailStatus.notConnected:
        return GmailConnectTile(
          isLoading: state.isConnecting,
          onConnect: _connectGmail,
        );
      case GmailStatus.scanning:
        return GmailScanCard(
          progress: state.progress,
          onNotifyMe: _notifyAndLeave,
        );
      case GmailStatus.done:
        return GmailFoundTile(
          count: state.gmailCount,
          onDisconnect: _notifier.disconnectGmail,
        );
    }
  }

  List<Widget> _searchResults(AddCardsState state) {
    if (!state.hasQuery) {
      if (state.cards.isNotEmpty || state.isScanning) return const [];
      return const [
        Padding(
          padding: EdgeInsets.fromLTRB(4, 10, 4, 0),
          child: Text(
            AppStrings.searchCardHelper,
            style: TextStyle(color: AppColors.textHint, fontSize: 13),
          ),
        ),
      ];
    }
    final results = state.results;
    if (state.isSearching && results.isEmpty) {
      return const [
        Padding(
          padding: EdgeInsets.only(top: 16),
          child: Center(
            child: SizedBox.square(
              dimension: 22,
              child: CircularProgressIndicator(strokeWidth: 2.5),
            ),
          ),
        ),
      ];
    }
    if (results.isEmpty) {
      return const [
        Padding(
          padding: EdgeInsets.fromLTRB(4, 12, 4, 0),
          child: Text(
            AppStrings.noCardsFound,
            style: TextStyle(color: AppColors.textHint, fontSize: 13),
          ),
        ),
      ];
    }
    return [
      const SizedBox(height: 10),
      ListGroup(
        children: [
          for (final card in results)
            CardResultRow(
              card: card,
              isAdded: state.isAdded(card),
              onAdd: () => _addCard(card),
            ),
        ],
      ),
    ];
  }

  /// Cards with more than one network / variant ask which one first.
  Future<void> _addCard(CreditCard card) async {
    FocusScope.of(context).unfocus();
    var picked = card;
    if (card.canChangeNetwork) {
      final option = await showCardVariantSheet(context, card);
      if (option == null || !mounted) return; // dismissed -> not added
      picked = card.withOption(option);
    }
    _notifier.addCard(picked);
    _search.clear();
    _notifier.search('');
  }

  Future<void> _connectGmail() async {
    FocusScope.of(context).unfocus();
    if (await showGmailConsentSheet(context)) _notifier.connectGmail();
  }

  Future<void> _editCard(String id) async {
    final card = ref.read(addCardsProvider).cards.firstWhere((c) => c.id == id);
    final picked = await showCardVariantSheet(context, card);
    if (picked == null) return;
    _notifier.changeOption(id, picked);
  }

  /// Keep reading the inbox in the background and go back to Home.
  void _notifyAndLeave() {
    _notifier.notifyWhenDone();
    context.pop();
  }
}

/// Sticky bottom: "Add a card to continue" (disabled) / "Continue, notify me
/// when done" (reading inbox) / "Done ✓" (has cards) + "Skip" link.
class _BottomActions extends StatelessWidget {
  const _BottomActions({
    required this.state,
    required this.onDone,
    required this.onNotifyMe,
    required this.onSkip,
  });

  final AddCardsState state;
  final VoidCallback onDone;
  final VoidCallback onNotifyMe;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    final hasCards = state.cards.isNotEmpty;
    final Widget button;
    if (state.isScanning) {
      button = CustomButton(
        cMargin: EdgeInsets.zero,
        borderRadius: 18,
        text: AppStrings.continueNotifyMe,
        icon: Icons.notifications_none_rounded,
        action: onNotifyMe,
      );
    } else if (hasCards) {
      button = CustomButton(
        cMargin: EdgeInsets.zero,
        borderRadius: 18,
        text: AppStrings.done,
        trailingIcon: Icons.check_rounded,
        showLoader: state.isSaving,
        action: onDone,
      );
    } else {
      button = CustomButton(
        cMargin: EdgeInsets.zero,
        borderRadius: 18,
        text: AppStrings.addACardToContinue,
        isEnabled: false,
        action: () {},
      );
    }

    return SafeArea(
      minimum: const EdgeInsets.fromLTRB(
        AppDimens.screenPadding,
        8,
        AppDimens.screenPadding,
        12,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          button,
          if (!hasCards || state.isScanning)
            TextButton(
              onPressed: onSkip,
              child: const Text(
                AppStrings.noCardSkip,
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
