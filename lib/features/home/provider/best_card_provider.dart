import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/app_constants.dart' show AppConstants;
import '../../cards/provider/cards_provider.dart';
import '../../circle/provider/circle_provider.dart';
import '../domain/repo/best_card_repo.dart';
import '../models/store.dart';
import 'journey_provider.dart';

export '../models/store.dart' show StoreMatch;

/// "Best card for the bill": search box + store rows.
class BestCardState {
  const BestCardState({
    this.query = '',
    this.matches = const [],
    this.isLoading = false,
  });

  final String query; // "Where is the bill?" box
  final List<StoreMatch> matches; // popular stores / search results
  final bool isLoading;

  bool get isSearching => query.trim().isNotEmpty;

  BestCardState copyWith({
    String? query,
    List<StoreMatch>? matches,
    bool? isLoading,
  }) => BestCardState(
    query: query ?? this.query,
    matches: matches ?? this.matches,
    isLoading: isLoading ?? this.isLoading,
  );
}

class BestCardNotifier extends Notifier<BestCardState> {
  Timer? _debounce;

  @override
  BestCardState build() {
    // Fetch again when the user's or the circle's cards change.
    ref.watch(cardsProvider.select((s) => s.myCards));
    ref.watch(circleProvider.select((s) => s.friends));
    ref.onDispose(() => _debounce?.cancel());

    final previous = stateOrNull;
    Future.microtask(() => _fetch(previous?.query ?? ''));
    return BestCardState(
      query: previous?.query ?? '',
      matches: previous?.matches ?? const [],
      isLoading: true,
    );
  }

  /// Debounced search. Empty -> popular stores.
  void search(String query) {
    _debounce?.cancel();
    state = state.copyWith(query: query, isLoading: true);
    _debounce = Timer(AppConstants.searchDebounce, () => _fetch(query));
  }

  Future<void> _fetch(String query) async {
    final result = await ref
        .read(bestCardRepoProvider)
        .getBestCards(query.trim());
    if (!ref.mounted || state.query != query) return; // user kept typing
    result.fold(
      (matches) {
        state = state.copyWith(matches: matches, isLoading: false);
        if (query.trim().isNotEmpty) {
          ref.read(journeyProvider.notifier).markSeen(JourneyFeature.bestCard);
        }
      },
      // Keep the last rows; the section is not worth an error snackbar.
      (_) => state = state.copyWith(isLoading: false),
    );
  }
}

final bestCardProvider =
    NotifierProvider.autoDispose<BestCardNotifier, BestCardState>(
      BestCardNotifier.new,
    );
