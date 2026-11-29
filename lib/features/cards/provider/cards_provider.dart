import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Everything the Cards tab shows.
class CardsState {
  const CardsState({this.isLoading = false});

  final bool isLoading; // spinner while the list of cards load
  // TODO: add the list of cards here when the API is ready.

  CardsState copyWith({bool? isLoading}) =>
      CardsState(isLoading: isLoading ?? this.isLoading);
}

class CardsNotifier extends Notifier<CardsState> {
  @override
  CardsState build() => const CardsState();

  // TODO: load the list of cards from the API.
}

/// autoDispose: fresh state after logout / next login.
final cardsProvider = NotifierProvider.autoDispose<CardsNotifier, CardsState>(
  CardsNotifier.new,
);
