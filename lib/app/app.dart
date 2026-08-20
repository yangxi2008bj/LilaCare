import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../core/theme/lila_theme.dart';
import '../providers/auth_store.dart';
import '../providers/lilacare_store.dart';
import '../providers/settings_store.dart';

class LilaCareApp extends StatelessWidget {
  const LilaCareApp({
    super.key,
    required this.auth,
    required this.store,
    required this.settings,
    required this.router,
  });

  final AuthStore auth;
  final LilaCareStore store;
  final SettingsStore settings;
  final GoRouter router;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthStore>.value(value: auth),
        ChangeNotifierProvider<LilaCareStore>.value(value: store),
        ChangeNotifierProvider<SettingsStore>.value(value: settings),
      ],
      child: _ThemedApp(router: router),
    );
  }
}

class _ThemedApp extends StatelessWidget {
  const _ThemedApp({required this.router});
  final GoRouter router;

  @override
  Widget build(BuildContext context) {
    final s = context.watch<SettingsStore>();
    return MaterialApp.router(
      title: 'LilaCare',
      debugShowCheckedModeBanner: false,
      scrollBehavior: const LilaScrollBehavior(),
      theme: LilaTheme.light(),
      darkTheme: LilaTheme.dark(),
      themeMode: s.themeMode,
      locale: s.locale,
      supportedLocales: const [Locale('zh'), Locale('en')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      routerConfig: router,
    );
  }
}
