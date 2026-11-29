import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Everything the News tab shows.
class NewsState {
  const NewsState({this.isLoading = false});

  final bool isLoading; // spinner while the news articles load
  // TODO: add the news articles here when the API is ready.

  NewsState copyWith({bool? isLoading}) =>
      NewsState(isLoading: isLoading ?? this.isLoading);
}

class NewsNotifier extends Notifier<NewsState> {
  @override
  NewsState build() => const NewsState();

  // TODO: load the news articles from the API.
}

/// autoDispose: fresh state after logout / next login.
final newsProvider = NotifierProvider.autoDispose<NewsNotifier, NewsState>(
  NewsNotifier.new,
);
