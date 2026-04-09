import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/login_screen.dart';
import '../../features/shell/main_shell_screen.dart';
import '../../features/milestones/milestones_screen.dart';
import '../../features/vaccination/vaccination_screen.dart';
import '../../features/baby_info/baby_info_screen.dart';
import '../../features/settings/settings_screen.dart';
import '../../providers/auth_store.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();

GoRouter createAppRouter(AuthStore auth) {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/',
    refreshListenable: auth,
    redirect: (context, state) {
      final loc = state.matchedLocation;
      final loggedIn = auth.isLoggedIn;
      if (!loggedIn && loc != '/login') return '/login';
      if (loggedIn && loc == '/login') return '/';
      return null;
    },
    routes: [
      GoRoute(path: '/login', builder: (_, __) => const LoginScreen()),
      GoRoute(path: '/', builder: (_, __) => const MainShellScreen()),
      GoRoute(path: '/milestones', builder: (_, __) => const MilestonesScreen()),
      GoRoute(path: '/vaccination', builder: (_, __) => const VaccinationScreen()),
      GoRoute(path: '/baby-info', builder: (_, __) => const BabyInfoScreen()),
      GoRoute(path: '/settings', builder: (_, __) => const SettingsScreen()),
    ],
  );
}
