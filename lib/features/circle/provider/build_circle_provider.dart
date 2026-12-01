import 'dart:async';

import 'package:flutter/widgets.dart' show AppLifecycleListener;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app/app_constants.dart' show AppConstants;
import '../../../app/app_strings.dart' show AppStrings;
import '../../../core/utils/message_utils.dart' show MessageUtils;
import '../../home/provider/journey_provider.dart';
import '../domain/repo/circle_repo.dart';
import '../domain/repo/contacts_repo.dart';
import '../domain/services/contacts_service.dart';
import '../models/circle_person.dart';
import 'circle_provider.dart';

/// Figma "Build your circle" (before / after contacts sync, search).
class BuildCircleState {
  const BuildCircleState({
    this.isSynced = false,
    this.isSyncing = false,
    this.contactsBlocked = false,
    this.onApp = const [],
    this.notOnApp = const [],
    this.requested = const {},
    this.invited = const {},
    this.query = '',
    this.results = const [],
    this.isSearching = false,
    this.isEntering = false,
  });

  final bool isSynced;
  final bool isSyncing;
  final bool contactsBlocked; // permission off for good -> "Open settings"
  final List<CirclePerson> onApp; // "From your contacts"
  final List<CirclePerson> notOnApp; // "Not on CardCircle yet"
  final Set<String> requested; // follow requests sent (person ids)
  final Set<String> invited; // invites sent (person ids)
  final String query;
  final List<CirclePerson> results; // search results for [query]
  final bool isSearching; // search call running
  final bool isEntering; // "Swipe to enter" / "Skip" call running

  bool get hasQuery => query.trim().isNotEmpty;

  BuildCircleState copyWith({
    bool? isSynced,
    bool? isSyncing,
    bool? contactsBlocked,
    List<CirclePerson>? onApp,
    List<CirclePerson>? notOnApp,
    Set<String>? requested,
    Set<String>? invited,
    String? query,
    List<CirclePerson>? results,
    bool? isSearching,
    bool? isEntering,
  }) => BuildCircleState(
    isSynced: isSynced ?? this.isSynced,
    isSyncing: isSyncing ?? this.isSyncing,
    contactsBlocked: contactsBlocked ?? this.contactsBlocked,
    onApp: onApp ?? this.onApp,
    notOnApp: notOnApp ?? this.notOnApp,
    requested: requested ?? this.requested,
    invited: invited ?? this.invited,
    query: query ?? this.query,
    results: results ?? this.results,
    isSearching: isSearching ?? this.isSearching,
    isEntering: isEntering ?? this.isEntering,
  );
}

class BuildCircleNotifier extends Notifier<BuildCircleState> {
  Timer? _searchDebounce;
  final _inFlight = <String>{}; // follow / cancel calls running
  bool _refreshing = false; // silent contacts refresh running

  CircleRepo get _repo => ref.read(circleRepoProvider);
  ContactsRepo get _contactsRepo => ref.read(contactsRepoProvider);
  MessageUtils get _messages => MessageUtils();
  JourneyNotifier get _journey => ref.read(journeyProvider.notifier);

  @override
  BuildCircleState build() {
    // Back in the foreground: the phonebook or the permission may have
    // changed in the meantime.
    final lifecycle = AppLifecycleListener(onResume: _refresh);
    ref.onDispose(() {
      _searchDebounce?.cancel();
      lifecycle.dispose();
    });
    Future.microtask(_refresh); // synced before -> lists without a tap
    return const BuildCircleState();
  }

  /// Ids the server says are already requested.
  Set<String> _requestedFrom(Iterable<CirclePerson> people) => {
    ...state.requested,
    for (final p in people)
      if (p.followStatus == FollowStatus.requested) p.id,
  };

  // ---------------- Contacts ----------------

  /// "Sync": read the address book, send its numbers (never names), then
  /// show who is on the app under the name saved in the phonebook.
  /// When permission is off for good, the tile opens Settings instead; the
  /// next tap asks again (the user may have turned it on there).
  Future<void> syncContacts() async {
    if (state.isSyncing || state.isSynced) return;
    final contactsService = ref.read(contactsServiceProvider);
    if (state.contactsBlocked) {
      state = state.copyWith(contactsBlocked: false);
      await contactsService.openSettings();
      return;
    }
    state = state.copyWith(isSyncing: true);
    final (access, contacts) = await contactsService.readContacts();
    if (!ref.mounted) return;
    if (access != ContactsAccess.granted) {
      state = state.copyWith(
        isSyncing: false,
        contactsBlocked: access == ContactsAccess.blocked,
      );
      _messages.showErrorMessage(AppStrings.contactsPermissionDenied);
      unawaited(_contactsRepo.forget()); // turned off after an earlier sync
      return;
    }
    final result = await _contactsRepo.sync(contacts);
    if (!ref.mounted) return;
    result.fold(
      (matches) {
        _showContacts(matches);
        _journey.markSeen(JourneyFeature.contactsSync);
      },
      (e) {
        state = state.copyWith(isSyncing: false);
        _messages.showErrorMessage(e.message);
      },
    );
  }

  /// Silent sync (no prompt, no spinner, no error) when this device synced
  /// before: on open and when the app comes back to the foreground.
  /// Permission turned off -> delete the numbers on the server.
  Future<void> _refresh() async {
    if (_refreshing || state.isSyncing) return;
    if (!state.isSynced && !await _contactsRepo.hasSynced()) return;
    _refreshing = true;
    try {
      final (access, contacts) = await ref
          .read(contactsServiceProvider)
          .readContacts(ask: false);
      if (!ref.mounted) return;
      if (access != ContactsAccess.granted) {
        await _contactsRepo.forget();
        if (ref.mounted) {
          state = state.copyWith(isSynced: false, onApp: [], notOnApp: []);
        }
        return;
      }
      final result = await _contactsRepo.sync(contacts);
      if (ref.mounted && result.isLeft) _showContacts(result.getLeft());
    } finally {
      _refreshing = false;
    }
  }

  void _showContacts(ContactMatches matches) {
    state = state.copyWith(
      isSyncing: false,
      isSynced: true,
      onApp: matches.onApp,
      notOnApp: matches.notOnApp,
      requested: _requestedFrom(matches.onApp),
    );
  }

  // ---------------- Search ----------------

  /// Debounced search: app users from the API + matching phone contacts.
  void search(String query) {
    _searchDebounce?.cancel();
    if (query.trim().isEmpty) {
      state = state.copyWith(query: query, results: [], isSearching: false);
      return;
    }
    state = state.copyWith(query: query, isSearching: true);
    _searchDebounce = Timer(AppConstants.searchDebounce, () async {
      final result = await _repo.searchUsers(query.trim());
      if (!ref.mounted || state.query != query) return; // user kept typing
      result.fold(
        (users) {
          final ids = users.map((u) => u.id).toSet();
          final contacts = state.notOnApp.where(
            (p) => p.matches(query) && !ids.contains(p.id),
          );
          state = state.copyWith(
            results: [...users, ...contacts],
            requested: _requestedFrom(users),
            isSearching: false,
          );
        },
        (e) {
          state = state.copyWith(results: [], isSearching: false);
          _messages.showErrorMessage(e.message);
        },
      );
    });
  }

  // ---------------- Follow / invite ----------------

  /// Follow <-> cancel request. Updates at once, undoes on error.
  Future<void> toggleFollow(String id) async {
    if (!_inFlight.add(id)) return;
    final wasRequested = state.requested.contains(id);
    _setRequested(id, !wasRequested);
    final result = wasRequested
        ? await _repo.cancelFollowRequest(id)
        : await _repo.sendFollowRequest(id);
    _inFlight.remove(id);
    if (!ref.mounted) return;
    if (result.isRight) {
      _setRequested(id, wasRequested);
      _messages.showErrorMessage(result.getRight().message);
    }
  }

  void _setRequested(String id, bool value) {
    final requested = {...state.requested};
    value ? requested.add(id) : requested.remove(id);
    state = state.copyWith(requested: requested);
  }

  /// Opens WhatsApp with the invite link (to one contact, or anyone).
  Future<void> invite([CirclePerson? person]) async {
    final link = await _repo.getInviteLink();
    if (!ref.mounted) return;
    if (link.isRight) {
      _messages.showErrorMessage(link.getRight().message);
      return;
    }
    final text = Uri.encodeComponent(
      '${AppStrings.inviteMessage}${link.getLeft()}',
    );
    final phone = person?.phone?.replaceAll(RegExp(r'\D'), '') ?? '';
    final uri = Uri.parse('https://wa.me/$phone?text=$text');
    var ok = false;
    try {
      ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {}
    if (!ok) {
      _messages.showErrorMessage(AppStrings.cannotOpenLink);
      return;
    }
    if (!ref.mounted) return;
    _journey.markSeen(JourneyFeature.inviteSent);
    if (person != null && ref.mounted) {
      state = state.copyWith(invited: {...state.invited, person.id});
    }
  }

  // ---------------- Done ----------------

  /// "Swipe to enter CardCircle" (Done). true when saved.
  Future<bool> enter() => _finish(JourneyMark.done);

  /// "Skip": step 2 marked skipped on the server. true when saved.
  Future<bool> skip() => _finish(JourneyMark.skipped);

  /// Marks the circle step on the server (POST /me/journey/marks; the
  /// response is the new journey, so Home needs no extra GET).
  Future<bool> _finish(String markState) async {
    if (state.isEntering) return false;
    state = state.copyWith(isEntering: true);
    var ok = true;
    if (markState == JourneyMark.done) {
      ok = await ref.read(circleProvider.notifier).completeSetup();
    }
    if (ok && ref.mounted) {
      ok = await _journey.markStep(JourneyStep.circle, markState);
    }
    if (ref.mounted) state = state.copyWith(isEntering: false);
    return ok;
  }
}

/// autoDispose: fresh every time the screen opens.
final buildCircleProvider =
    NotifierProvider.autoDispose<BuildCircleNotifier, BuildCircleState>(
      BuildCircleNotifier.new,
    );
