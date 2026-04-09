import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/models/local_user.dart';

/// 本地多账号认证；登录凭证（用户名+密码）直接持久化到 SharedPreferences，
/// 重启后用存储的凭证自动登录，不依赖 session ID。
class AuthStore extends ChangeNotifier {
  static const _kAccounts = 'lila_accounts';
  static const _kSavedUser = 'lila_saved_username';
  static const _kSavedPass = 'lila_saved_password';

  final List<LocalUserAccount> _accounts = [];
  String? _currentUserId;

  List<LocalUserAccount> get accounts => List.unmodifiable(_accounts);

  bool get isLoggedIn => _currentUserId != null;

  String? get currentUserId => _currentUserId;

  String? get currentUsername {
    final id = _currentUserId;
    if (id == null) return null;
    try {
      return _accounts.firstWhere((a) => a.id == id).username;
    } catch (_) {
      return null;
    }
  }

  /// 启动时调用：从本地加载账号列表，然后用保存的用户名+密码自动登录。
  Future<void> load() async {
    final p = await SharedPreferences.getInstance();

    // 1. 加载账号列表
    final raw = p.getString(_kAccounts);
    _accounts.clear();
    if (raw != null) {
      final list = jsonDecode(raw) as List<dynamic>;
      _accounts.addAll(
        list.map((e) => LocalUserAccount.fromJson(e as Map<String, dynamic>)),
      );
    }

    // 2. 兼容旧版 session 方式——迁移后删除旧 key
    const legacySession = 'lila_session_user_id';
    final oldSessionId = p.getString(legacySession);
    if (oldSessionId != null) {
      await p.remove(legacySession);
    }

    // 3. 用保存的用户名+密码尝试自动登录
    final savedUser = p.getString(_kSavedUser);
    final savedPass = p.getString(_kSavedPass);
    if (savedUser != null && savedPass != null) {
      _autoLogin(savedUser, savedPass);
      if (_currentUserId == null) {
        await p.remove(_kSavedUser);
        await p.remove(_kSavedPass);
      }
    }

    notifyListeners();
  }

  /// 注册成功返回 null；否则返回错误文案
  Future<String?> register(String username, String password) async {
    final name = username.trim();
    if (name.length < 2) return '用户名至少 2 个字';
    if (password.length < 4) return '密码至少 4 位';

    final lower = name.toLowerCase();
    if (_accounts.any((a) => a.username.toLowerCase() == lower)) {
      return '该用户名已存在';
    }

    final id = DateTime.now().microsecondsSinceEpoch.toString();
    final salt = _randomSalt();
    final hash = _hashPassword(password, salt);
    _accounts.add(
      LocalUserAccount(
        id: id,
        username: name,
        passwordHash: hash,
        salt: salt,
      ),
    );
    _currentUserId = id;
    notifyListeners();
    await _persistAccounts();
    await _saveCredentials(name, password);
    return null;
  }

  /// 登录是否成功
  Future<bool> login(String username, String password) async {
    final name = username.trim();
    final lower = name.toLowerCase();
    LocalUserAccount? user;
    for (final a in _accounts) {
      if (a.username.toLowerCase() == lower) {
        user = a;
        break;
      }
    }
    if (user == null) return false;
    final hash = _hashPassword(password, user.salt);
    if (hash != user.passwordHash) return false;
    _currentUserId = user.id;
    notifyListeners();
    await _saveCredentials(name, password);
    return true;
  }

  Future<void> logout() async {
    _currentUserId = null;
    notifyListeners();
    final p = await SharedPreferences.getInstance();
    await p.remove(_kSavedUser);
    await p.remove(_kSavedPass);
  }

  /// 验证当前登录用户的密码是否正确
  bool verifyPassword(String password) {
    final id = _currentUserId;
    if (id == null) return false;
    LocalUserAccount? user;
    for (final a in _accounts) {
      if (a.id == id) {
        user = a;
        break;
      }
    }
    if (user == null) return false;
    return _hashPassword(password, user.salt) == user.passwordHash;
  }

  // --------------- private ---------------

  /// load() 中同步验证已保存的凭证
  void _autoLogin(String username, String password) {
    final lower = username.toLowerCase();
    for (final a in _accounts) {
      if (a.username.toLowerCase() == lower) {
        final hash = _hashPassword(password, a.salt);
        if (hash == a.passwordHash) {
          _currentUserId = a.id;
        }
        return;
      }
    }
  }

  static String _hashPassword(String password, String salt) {
    return sha256.convert(utf8.encode('$password$salt')).toString();
  }

  static String _randomSalt() {
    final r = Random.secure();
    return List.generate(32, (_) => r.nextInt(16).toRadixString(16)).join();
  }

  Future<void> _persistAccounts() async {
    final p = await SharedPreferences.getInstance();
    await p.setString(
      _kAccounts,
      jsonEncode(_accounts.map((e) => e.toJson()).toList()),
    );
  }

  Future<void> _saveCredentials(String username, String password) async {
    final p = await SharedPreferences.getInstance();
    await p.setString(_kSavedUser, username);
    await p.setString(_kSavedPass, password);
  }
}
