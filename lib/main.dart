import 'package:flutter/material.dart';

import 'app/app.dart';
import 'app/router/app_router.dart';
import 'providers/auth_store.dart';
import 'providers/lilacare_store.dart';
import 'providers/settings_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final auth = AuthStore();
  await auth.load();

  final store = LilaCareStore();
  final uid = auth.currentUserId;
  if (uid != null) {
    await store.loadForUser(uid);
  }

  final settings = SettingsStore();
  await settings.load();

  final router = createAppRouter(auth);

  runApp(LilaCareApp(auth: auth, store: store, settings: settings, router: router));
}
