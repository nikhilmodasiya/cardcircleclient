import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/auth/provider/auth_provider.dart';
import '../features/auth/screens/create_profile_screen.dart';
import '../features/auth/screens/login_screen.dart';
import '../features/auth/screens/otp_screen.dart';
import '../features/cards/screens/add_cards_screen.dart';
import '../features/circle/screens/build_circle_screen.dart';
import '../features/circle/provider/your_people_provider.dart' show PeopleTab;
import '../features/circle/models/circle_person.dart' show CircleFriend;
import '../features/circle/screens/blocked_people_screen.dart';
import '../features/circle/screens/friend_profile_screen.dart';
import '../features/circle/screens/your_circle_screen.dart';
import '../features/circle/screens/your_people_screen.dart';
import '../features/config/screens/force_update_screen.dart';
import '../features/dashboard/screens/dashboard_screen.dart';
import '../features/onboarding/screens/onboarding_screen.dart';
import '../features/profile/screens/profile_screen.dart';

/// Screens only for logged-out users / onboarding.
const _authRoutes = [
  '/splash',
  '/force-update',
  '/login',
  '/otp',
  '/create-profile',
  '/onboarding',
];

final routerProvider = Provider<GoRouter>((ref) {
  // Re-run `redirect` only when auth status changes (not on every keystroke).
  final status = ValueNotifier<AuthStatus>(ref.read(authProvider).status);
  ref.listen<AuthStatus>(
    authProvider.select((s) => s.status),
    (_, next) => status.value = next,
  );
  ref.onDispose(status.dispose);

  return GoRouter(
    initialLocation: '/splash',
    refreshListenable: status,
    redirect: (context, state) {
      final loc = state.matchedLocation;

      switch (status.value) {
        case AuthStatus.checking:
          return loc == '/splash' ? null : '/splash';
        case AuthStatus.forceUpdate:
          return loc == '/force-update' ? null : '/force-update';
        case AuthStatus.loggedOut:
          return (loc == '/login' || loc == '/otp') ? null : '/login';
        case AuthStatus.needsProfile:
          return loc == '/create-profile' ? null : '/create-profile';
        case AuthStatus.onboarding:
          return loc == '/onboarding' ? null : '/onboarding';
        case AuthStatus.loggedIn:
          return _authRoutes.contains(loc) ? '/dashboard' : null;
      }
    },
    routes: [
      GoRoute(
        path: '/splash',
        builder: (_, _) =>
            const Scaffold(body: Center(child: CircularProgressIndicator())),
      ),
      GoRoute(
        path: '/force-update',
        builder: (_, _) => const ForceUpdateScreen(),
      ),
      GoRoute(path: '/login', builder: (_, _) => const LoginScreen()),
      GoRoute(path: '/otp', builder: (_, _) => const OtpScreen()),
      GoRoute(
        path: '/create-profile',
        builder: (_, _) => const CreateProfileScreen(),
      ),
      GoRoute(path: '/onboarding', builder: (_, _) => const OnboardingScreen()),
      GoRoute(path: '/dashboard', builder: (_, _) => const DashboardScreen()),
      GoRoute(path: '/profile', builder: (_, _) => const ProfileScreen()),
      GoRoute(path: '/add-cards', builder: (_, _) => const AddCardsScreen()),
      GoRoute(
        path: '/build-circle',
        builder: (_, _) => const BuildCircleScreen(),
      ),
      // Same screen after setup: no steps / Skip / swipe.
      GoRoute(
        path: '/add-people',
        builder: (_, _) => const BuildCircleScreen(isSetup: false),
      ),
      GoRoute(path: '/circle', builder: (_, _) => const YourCircleScreen()),
      GoRoute(path: '/blocked', builder: (_, _) => const BlockedPeopleScreen()),
      GoRoute(
        path: '/friend/:id',
        builder: (_, state) => FriendProfileScreen(
          friendId: state.pathParameters['id']!,
          friend: state.extra is CircleFriend
              ? state.extra! as CircleFriend
              : null,
        ),
      ),
      // /your-people?tab=following|followers (default followers)
      GoRoute(
        path: '/your-people',
        builder: (_, state) => YourPeopleScreen(
          initialTab: state.uri.queryParameters['tab'] == 'following'
              ? PeopleTab.following
              : PeopleTab.followers,
        ),
      ),
    ],
  );
});
