import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Everything the Community tab shows.
class CommunityState {
  const CommunityState({this.isLoading = false});

  final bool isLoading; // spinner while the community posts load
  // TODO: add the community posts here when the API is ready.

  CommunityState copyWith({bool? isLoading}) =>
      CommunityState(isLoading: isLoading ?? this.isLoading);
}

class CommunityNotifier extends Notifier<CommunityState> {
  @override
  CommunityState build() => const CommunityState();

  // TODO: load the community posts from the API.
}

/// autoDispose: fresh state after logout / next login.
final communityProvider =
    NotifierProvider.autoDispose<CommunityNotifier, CommunityState>(
      CommunityNotifier.new,
    );
