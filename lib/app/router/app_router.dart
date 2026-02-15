import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/home/home_screen.dart';
import '../../features/growth/growth_screen.dart';
import '../../features/milestones/milestones_screen.dart';
import '../../features/album/album_screen.dart';
import '../../features/vaccination/vaccination_screen.dart';
import '../../features/baby_info/baby_info_screen.dart';
import '../../features/settings/settings_screen.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();

GoRouter createAppRouter() {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: '/growth',
        builder: (context, state) => const GrowthScreen(),
      ),
      GoRoute(
        path: '/milestones',
        builder: (context, state) => const MilestonesScreen(),
      ),
      GoRoute(
        path: '/album',
        builder: (context, state) => const AlbumScreen(),
      ),
      GoRoute(
        path: '/vaccination',
        builder: (context, state) => const VaccinationScreen(),
      ),
      GoRoute(
        path: '/baby-info',
        builder: (context, state) => const BabyInfoScreen(),
      ),
      GoRoute(
        path: '/settings',
        builder: (context, state) => const SettingsScreen(),
      ),
    ],
  );
}
