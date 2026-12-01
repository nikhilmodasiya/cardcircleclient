import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/app_constants.dart' show AppConstants;
import '../../../app/app_strings.dart' show AppStrings;
import '../../../core/utils/message_utils.dart' show MessageUtils;
import '../../home/provider/journey_provider.dart';
import '../domain/repo/cards_repo.dart';
import '../domain/services/gmail_auth_service.dart';
import '../models/credit_card.dart';
import '../models/gmail_import.dart';
import 'cards_provider.dart';

export '../models/gmail_import.dart' show GmailStatus;

/// Figma "Add your cards" (empty / reading inbox / found in Gmail).
class AddCardsState {
  const AddCardsState({
    this.gmail = GmailStatus.notConnected,
    this.progress = 0,
    this.isConnecting = false,
    this.cards = const [],
    this.query = '',
    this.results = const [],
    this.isSearching = false,
    this.isSaving = false,
  });

  final GmailStatus gmail;
  final double progress; // 0..1 while reading the inbox
  final bool isConnecting; // Google consent / connect call running
  final List<CreditCard> cards; // the list under "Your cards"
  final String query; // search box text
  final List<CreditCard> results; // catalog matches for [query]
  final bool isSearching; // catalog search running
  final bool isSaving; // "Done" running

  bool get isScanning => gmail == GmailStatus.scanning;
  bool get hasQuery => query.trim().isNotEmpty;
  int get gmailCount => cards.where((c) => c.source == CardSource.gmail).length;

  /// True when [card] (or another network of it) is in the list.
  bool isAdded(CreditCard card) => cards.any((c) => card.hasId(c.id));

  AddCardsState copyWith({
    GmailStatus? gmail,
    double? progress,
    bool? isConnecting,
    List<CreditCard>? cards,
    String? query,
    List<CreditCard>? results,
    bool? isSearching,
    bool? isSaving,
  }) => AddCardsState(
    gmail: gmail ?? this.gmail,
    progress: progress ?? this.progress,
    isConnecting: isConnecting ?? this.isConnecting,
    cards: cards ?? this.cards,
    query: query ?? this.query,
    results: results ?? this.results,
    isSearching: isSearching ?? this.isSearching,
    isSaving: isSaving ?? this.isSaving,
  );
}

class AddCardsNotifier extends Notifier<AddCardsState> {
  Timer? _pollTimer;
  Timer? _searchDebounce;
  void Function()? _releaseKeepAlive; // scan keeps going after "notify me"
  bool _notifyWhenDone = false;
  final _removedGmailIds = <String>{}; // removed by the user while scanning
  bool _scannedHere = false; // saw this import running on this screen

  /// Wallet cards the user tapped ✕ on. Only these are DELETEd on "Done";
  /// a card is never deleted just because it is missing from this screen.
  final _removedWalletIds = <String>{};

  Set<String> get _walletIds =>
      ref.read(cardsProvider).myCards.map((c) => c.id).toSet();

  CardsRepo get _repo => ref.read(cardsRepoProvider);
  MessageUtils get _messages => MessageUtils();

  @override
  AddCardsState build() {
    ref.onDispose(() {
      _pollTimer?.cancel();
      _searchDebounce?.cancel();
    });
    // Pick up an import that is still running (user left with "notify me").
    Future.microtask(_refreshImport);
    // Keeps the wallet alive while this screen is open, and shows wallet
    // cards that finish loading after the screen opened.
    ref.listen(cardsProvider.select((s) => s.myCards), (_, wallet) {
      final ids = state.cards.map((c) => c.id).toSet();
      final late = wallet.where(
        (c) => !ids.contains(c.id) && !_removedWalletIds.contains(c.id),
      );
      if (late.isNotEmpty) {
        state = state.copyWith(cards: [...late, ...state.cards]);
      }
    });
    // Start from what is already in the wallet ("tap to change").
    return AddCardsState(cards: ref.read(cardsProvider).myCards);
  }

  // ---------------- Gmail ----------------

  /// User agreed in the Gmail sheet.
  Future<void> connectGmail() async {
    if (state.isConnecting || state.isScanning) return;
    state = state.copyWith(isConnecting: true);
    final authCode = await ref.read(gmailAuthServiceProvider).requestAccess();
    if (!ref.mounted) return;
    if (authCode == null) {
      state = state.copyWith(isConnecting: false); // user cancelled
      return;
    }
    final result = await _repo.connectGmail(authCode);
    if (!ref.mounted) return;
    state = state.copyWith(isConnecting: false);
    result.fold((import) {
      _applyImport(import);
      ref.read(journeyProvider.notifier).markSeen(JourneyFeature.gmailImport);
    }, (e) => _messages.showErrorMessage(e.message));
  }

  Future<void> _refreshImport() async {
    final result = await _repo.getGmailImport();
    if (!ref.mounted) return;
    // Polling errors are ignored: the next tick tries again.
    result.fold(_applyImport, (_) {});
  }

  /// Merge server progress + found cards into the screen state.
  void _applyImport(GmailImport import) {
    if (import.status == GmailStatus.scanning) _scannedHere = true;
    var cards = state.cards;
    // An import that finished before this screen opened is already in the
    // wallet (the user may have removed some since), so don't add it again.
    final found = _scannedHere ? import.cards : const <CreditCard>[];
    for (final card in found) {
      if (_removedGmailIds.contains(card.id)) continue;
      if (cards.any((c) => c.id == card.id)) continue;
      cards = [...cards, card];
    }
    state = state.copyWith(
      gmail: import.status,
      progress: import.progress,
      cards: cards,
    );

    if (import.status == GmailStatus.scanning) {
      _pollTimer ??= Timer.periodic(
        AppConstants.gmailPollInterval,
        (_) => _refreshImport(),
      );
    } else {
      _pollTimer?.cancel();
      _pollTimer = null;
      if (import.status == GmailStatus.done) _onImportDone();
    }
  }

  Future<void> _onImportDone() async {
    if (!_notifyWhenDone) return;
    _notifyWhenDone = false;
    // Screen is closed: save what we found and tell the user.
    // (The server also sends a push; this covers the app being open.)
    final saved = await ref.read(cardsProvider.notifier).addCards(state.cards);
    if (saved) {
      final n = state.gmailCount;
      _messages.showSuccessMessage(
        '$n ${n == 1 ? AppStrings.cardFound : AppStrings.cardsFound} '
        '${AppStrings.cardsFoundInGmail}',
      );
    }
    _releaseKeepAlive?.call();
    _releaseKeepAlive = null;
  }

  /// "Notify me when it's done": keep polling after the screen closes.
  void notifyWhenDone() {
    if (!state.isScanning) return;
    _notifyWhenDone = true;
    _releaseKeepAlive ??= ref.keepAlive().close;
    _repo.notifyWhenGmailDone(); // push from the server; errors don't matter
    _messages.showSuccessMessage(AppStrings.willNotifyYou);
  }

  /// Remove Gmail + every card it found.
  Future<void> disconnectGmail() async {
    final result = await _repo.disconnectGmail();
    if (!ref.mounted) return;
    result.fold((_) {
      _pollTimer?.cancel();
      _pollTimer = null;
      _removedGmailIds.clear();
      state = state.copyWith(
        gmail: GmailStatus.notConnected,
        progress: 0,
        cards: state.cards.where((c) => c.source != CardSource.gmail).toList(),
      );
    }, (e) => _messages.showErrorMessage(e.message));
  }

  // ---------------- Search ----------------

  /// Debounced catalog search.
  void search(String query) {
    _searchDebounce?.cancel();
    if (query.trim().isEmpty) {
      state = state.copyWith(query: query, results: [], isSearching: false);
      return;
    }
    state = state.copyWith(query: query, isSearching: true);
    _searchDebounce = Timer(AppConstants.cardSearchDebounce, () async {
      final result = await _repo.searchCatalog(query.trim());
      // Ignore old answers when the user kept typing.
      if (!ref.mounted || state.query != query) return;
      result.fold(
        (cards) => state = state.copyWith(results: cards, isSearching: false),
        (e) {
          state = state.copyWith(results: [], isSearching: false);
          _messages.showErrorMessage(e.message);
        },
      );
    });
  }

  // ---------------- List ----------------

  /// Adds the first network of a search result; the user can switch it
  /// with the network chip (see [changeOption]).
  void addCard(CreditCard card) {
    if (state.isAdded(card)) return;
    _removedGmailIds.remove(card.id);
    _removedWalletIds.remove(card.id);
    state = state.copyWith(
      cards: [
        ...state.cards,
        card.copyWith(source: CardSource.manual),
      ],
    );
  }

  void removeCard(String id) {
    final card = state.cards.where((c) => c.id == id).firstOrNull;
    if (card?.source == CardSource.gmail) _removedGmailIds.add(id);
    if (_walletIds.contains(id)) _removedWalletIds.add(id);
    state = state.copyWith(
      cards: state.cards.where((c) => c.id != id).toList(),
    );
  }

  /// Switch a card to another network / tier (a different card id).
  void changeOption(String id, CardOption option) {
    if (id == option.id) return;
    _removedGmailIds.remove(option.id);
    _removedWalletIds.remove(option.id);
    if (_walletIds.contains(id)) _removedWalletIds.add(id);
    state = state.copyWith(
      cards: [
        for (final c in state.cards)
          if (c.id == id)
            c.withOption(option)
          else if (c.id != option.id) // already in the list -> merge
            c,
      ],
    );
  }

  /// "Done": POST the new cards, DELETE the ones the user removed.
  /// true when saved.
  Future<bool> save() async {
    if (state.isSaving) return false;
    final walletIds = _walletIds;
    final added = state.cards.where((c) => !walletIds.contains(c.id)).toList();
    final removed = _removedWalletIds.intersection(walletIds);
    if (added.isEmpty && removed.isEmpty) return true;

    state = state.copyWith(isSaving: true);
    final ok = await ref
        .read(cardsProvider.notifier)
        .applyChanges(added: added, removedIds: removed);
    if (ref.mounted) state = state.copyWith(isSaving: false);
    return ok;
  }
}

/// autoDispose: fresh every time the screen opens.
final addCardsProvider =
    NotifierProvider.autoDispose<AddCardsNotifier, AddCardsState>(
      AddCardsNotifier.new,
    );
