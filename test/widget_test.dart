import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lila_care/app/app.dart';
import 'package:lila_care/app/router/app_router.dart';
import 'package:lila_care/data/models/diet_entry.dart';
import 'package:lila_care/providers/auth_store.dart';
import 'package:lila_care/providers/lilacare_store.dart';
import 'package:lila_care/providers/settings_store.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  LilaCareApp buildApp(AuthStore auth, LilaCareStore store) {
    final settings = SettingsStore();
    final router = createAppRouter(auth);
    return LilaCareApp(auth: auth, store: store, settings: settings, router: router);
  }

  testWidgets('未登录显示登录页', (WidgetTester tester) async {
    final auth = AuthStore();
    await auth.load();
    final store = LilaCareStore();
    await tester.pumpWidget(buildApp(auth, store));
    await tester.pump();
    expect(find.textContaining('注册'), findsWidgets);
    expect(find.text('登录'), findsWidgets);
  });

  testWidgets('注册并加载后无宝宝时显示引导', (WidgetTester tester) async {
    final auth = AuthStore();
    await auth.load();
    expect(await auth.register('testuser', 'passpass'), isNull);
    final store = LilaCareStore();
    await store.loadForUser(auth.currentUserId!);
    await tester.pumpWidget(buildApp(auth, store));
    await tester.pump();
    expect(find.textContaining('先认识一下'), findsOneWidget);
  });

  test('凭证持久化：新建 AuthStore 用保存的用户名+密码自动登录', () async {
    final auth1 = AuthStore();
    await auth1.load();
    expect(await auth1.register('persist_u', 'pass1234'), isNull);
    final uid = auth1.currentUserId;
    expect(uid, isNotNull);

    final auth2 = AuthStore();
    await auth2.load();
    expect(auth2.isLoggedIn, true);
    expect(auth2.currentUserId, uid);
    expect(auth2.currentUsername, 'persist_u');
  });

  test('登出后清除本地凭证', () async {
    final auth1 = AuthStore();
    await auth1.load();
    await auth1.register('logout_u', 'pass5678');
    await auth1.logout();
    final auth2 = AuthStore();
    await auth2.load();
    expect(auth2.isLoggedIn, false);
  });

  test('diet 持久化', () async {
    final auth = AuthStore();
    await auth.load();
    await auth.register('data_u', 'datapass');
    final uid = auth.currentUserId!;
    final s1 = LilaCareStore();
    await s1.loadForUser(uid);
    await s1.addDiet(type: DietMealType.breastMilk, amountMl: 120);
    final s2 = LilaCareStore();
    await s2.loadForUser(uid);
    expect(s2.dietEntries.length, 1);
    expect(s2.dietEntries.first.amountMl, 120);
  });

  test('里程碑持久化', () async {
    final auth = AuthStore();
    await auth.load();
    await auth.register('ms_user', 'mspass99');
    final uid = auth.currentUserId!;
    final s1 = LilaCareStore();
    await s1.loadForUser(uid);
    await s1.setMilestone('first_smile', DateTime(2025, 3, 15));
    expect(s1.milestoneFor('first_smile')?.achievedDate, DateTime(2025, 3, 15));

    final s2 = LilaCareStore();
    await s2.loadForUser(uid);
    expect(s2.milestones.length, 1);
    expect(s2.milestoneFor('first_smile')?.achievedDate, DateTime(2025, 3, 15));
  });

  test('疫苗记录持久化', () async {
    final auth = AuthStore();
    await auth.load();
    await auth.register('vac_user', 'vacpass1');
    final uid = auth.currentUserId!;
    final s1 = LilaCareStore();
    await s1.loadForUser(uid);
    await s1.setVaccination('bcg', 1, DateTime(2025, 1, 1));
    await s1.setVaccination('hepb', 1, DateTime(2025, 1, 1));

    final s2 = LilaCareStore();
    await s2.loadForUser(uid);
    expect(s2.vaccinations.length, 2);
    expect(s2.vaccinationFor('bcg', 1)?.dateGiven, DateTime(2025, 1, 1));
    expect(s2.completedVaccineDoseKeys, containsAll(['bcg_1', 'hepb_1']));
  });

  test('settings 持久化', () async {
    final s1 = SettingsStore();
    await s1.load();
    expect(s1.themeMode, ThemeMode.system);
    await s1.setThemeMode(ThemeMode.dark);
    await s1.setLocale(const Locale('en'));
    await s1.setReminders(false);

    final s2 = SettingsStore();
    await s2.load();
    expect(s2.themeMode, ThemeMode.dark);
    expect(s2.locale, const Locale('en'));
    expect(s2.reminders, false);
  });
}
