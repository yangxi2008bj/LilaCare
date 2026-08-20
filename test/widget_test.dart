import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lila_care/app/app.dart';
import 'package:lila_care/app/router/app_router.dart';
import 'package:lila_care/data/api/auth_api.dart';
import 'package:lila_care/data/api/user_data_api.dart';
import 'package:lila_care/data/models/diet_entry.dart';
import 'package:lila_care/providers/auth_store.dart';
import 'package:lila_care/providers/lilacare_store.dart';
import 'package:lila_care/providers/settings_store.dart';

/// 内存版 AuthApi，模拟后端账号存储，供测试注入（无需真实后端）。
class FakeAuthApi implements AuthApi {
  // 用户名(lower) -> (id, username, password)
  static final Map<String, ({String id, String username, String password})>
      _users = {};
  static int _seq = 0;

  static void reset() => _users.clear();

  @override
  Future<AuthUser> register(String username, String password) async {
    final lower = username.toLowerCase();
    if (_users.containsKey(lower)) {
      throw AuthException('username_taken', '该用户名已被注册', statusCode: 400);
    }
    final id = '${++_seq}';
    _users[lower] = (id: id, username: username, password: password);
    return AuthUser(userId: id, username: username);
  }

  @override
  Future<AuthUser> login(String username, String password) async {
    final u = _users[username.toLowerCase()];
    if (u == null) {
      throw AuthException('user_not_found', '该用户名尚未注册', statusCode: 401);
    }
    if (u.password != password) {
      throw AuthException('wrong_password', '密码不正确', statusCode: 401);
    }
    return AuthUser(userId: u.id, username: u.username);
  }
}

/// 内存版 UserDataApi，模拟后端数据文档存储，供测试注入（无需真实后端）。
class FakeUserDataApi implements UserDataApi {
  // userId -> 数据文档（深拷贝后的 JSON map）
  static final Map<String, Map<String, dynamic>> _docs = {};

  static void reset() => _docs.clear();

  @override
  Future<Map<String, dynamic>> fetch(String userId) async {
    final d = _docs[userId];
    return d == null ? {} : Map<String, dynamic>.from(d);
  }

  @override
  Future<void> save(String userId, Map<String, dynamic> data) async {
    _docs[userId] = Map<String, dynamic>.from(data);
  }
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    FakeAuthApi.reset();
    FakeUserDataApi.reset();
  });

  AuthStore newAuth() => AuthStore(api: FakeAuthApi());

  LilaCareStore newStore() => LilaCareStore(api: FakeUserDataApi());

  LilaCareApp buildApp(AuthStore auth, LilaCareStore store) {
    final settings = SettingsStore();
    final router = createAppRouter(auth);
    return LilaCareApp(auth: auth, store: store, settings: settings, router: router);
  }

  testWidgets('未登录显示登录页', (WidgetTester tester) async {
    final auth = newAuth();
    await auth.load();
    final store = newStore();
    await tester.pumpWidget(buildApp(auth, store));
    await tester.pump();
    expect(find.textContaining('注册'), findsWidgets);
    expect(find.text('登录'), findsWidgets);
  });

  testWidgets('注册并加载后无宝宝时显示引导', (WidgetTester tester) async {
    final auth = newAuth();
    await auth.load();
    expect(await auth.register('testuser', 'passpass'), RegisterResult.success);
    final store = newStore();
    await store.loadForUser(auth.currentUserId!);
    await tester.pumpWidget(buildApp(auth, store));
    await tester.pump();
    expect(find.textContaining('先认识一下'), findsOneWidget);
  });

  test('凭证持久化：新建 AuthStore 用保存的用户名+密码自动登录', () async {
    final auth1 = newAuth();
    await auth1.load();
    expect(await auth1.register('persist_u', 'pass1234'), RegisterResult.success);
    final uid = auth1.currentUserId;
    expect(uid, isNotNull);

    final auth2 = newAuth();
    await auth2.load();
    expect(auth2.isLoggedIn, true);
    expect(auth2.currentUserId, uid);
    expect(auth2.currentUsername, 'persist_u');
  });

  test('登出后清除本地凭证', () async {
    final auth1 = newAuth();
    await auth1.load();
    await auth1.register('logout_u', 'pass5678');
    await auth1.logout();
    final auth2 = newAuth();
    await auth2.load();
    expect(auth2.isLoggedIn, false);
  });

  test('diet 持久化到后端', () async {
    final auth = newAuth();
    await auth.load();
    await auth.register('data_u', 'datapass');
    final uid = auth.currentUserId!;
    final s1 = newStore();
    await s1.loadForUser(uid);
    await s1.addDiet(type: DietMealType.breastMilk, amountMl: 120);
    final s2 = newStore();
    await s2.loadForUser(uid);
    expect(s2.dietEntries.length, 1);
    expect(s2.dietEntries.first.amountMl, 120);
  });

  test('里程碑持久化到后端', () async {
    final auth = newAuth();
    await auth.load();
    await auth.register('ms_user', 'mspass99');
    final uid = auth.currentUserId!;
    final s1 = newStore();
    await s1.loadForUser(uid);
    await s1.setMilestone('first_smile', DateTime(2025, 3, 15));
    expect(s1.milestoneFor('first_smile')?.achievedDate, DateTime(2025, 3, 15));

    final s2 = newStore();
    await s2.loadForUser(uid);
    expect(s2.milestones.length, 1);
    expect(s2.milestoneFor('first_smile')?.achievedDate, DateTime(2025, 3, 15));
  });

  test('疫苗记录持久化到后端', () async {
    final auth = newAuth();
    await auth.load();
    await auth.register('vac_user', 'vacpass1');
    final uid = auth.currentUserId!;
    final s1 = newStore();
    await s1.loadForUser(uid);
    await s1.setVaccination('bcg', 1, DateTime(2025, 1, 1));
    await s1.setVaccination('hepb', 1, DateTime(2025, 1, 1));

    final s2 = newStore();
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
