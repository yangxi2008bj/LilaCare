import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/api/auth_api.dart';

/// 登录结果，便于界面给出针对性的友好提示
enum LoginResult {
  success,
  emptyInput,
  userNotFound,
  wrongPassword,
  networkError,
}

/// 注册结果，便于界面给出针对性的友好提示
enum RegisterResult {
  success,
  usernameTooShort,
  passwordTooShort,
  usernameTaken,
  networkError,
}

/// 账号认证：注册 / 登录 / 校验均由后端完成，账号持久化在后端 users.json。
///
/// 本地（SharedPreferences）只缓存“上次登录的用户名+密码”，用于重启后自动登录，
/// 因此换浏览器 / 清缓存后仍可用同一账号重新登录，数据不会丢。
class AuthStore extends ChangeNotifier {
  AuthStore({AuthApi? api}) : _api = api ?? AuthApi();

  final AuthApi _api;

  static const _kSavedUser = 'lila_saved_username';
  static const _kSavedPass = 'lila_saved_password';

  String? _currentUserId;
  String? _currentUsername;
  // 当前会话密码，仅存于内存，用于本地二次校验（verifyPassword），不持久化明文到磁盘之外
  String? _currentPassword;

  bool get isLoggedIn => _currentUserId != null;

  String? get currentUserId => _currentUserId;

  String? get currentUsername => _currentUsername;

  /// 启动时调用：用本地保存的凭证向后端自动登录。
  Future<void> load() async {
    final p = await SharedPreferences.getInstance();

    // 清理旧版本遗留的本地账号/session 数据
    await p.remove('lila_accounts');
    await p.remove('lila_session_user_id');

    final savedUser = p.getString(_kSavedUser);
    final savedPass = p.getString(_kSavedPass);
    if (savedUser == null || savedPass == null) {
      notifyListeners();
      return;
    }

    try {
      final user = await _api.login(savedUser, savedPass);
      _applyLoggedIn(user.userId, user.username, savedPass);
    } on AuthException {
      // 后端明确拒绝（账号被删/改密），清除失效凭证
      await _clearCredentials();
    } catch (_) {
      // 网络/后端不可用：保留凭证，保持未登录，待后端恢复后重启可自动登录
    }
    notifyListeners();
  }

  /// 注册；区分失败原因供界面提示
  Future<RegisterResult> register(String username, String password) async {
    final name = username.trim();
    if (name.length < 2) return RegisterResult.usernameTooShort;
    if (password.length < 4) return RegisterResult.passwordTooShort;

    try {
      final user = await _api.register(name, password);
      _applyLoggedIn(user.userId, user.username, password);
      await _saveCredentials(name, password);
      return RegisterResult.success;
    } on AuthException catch (e) {
      switch (e.code) {
        case 'username_taken':
          return RegisterResult.usernameTaken;
        case 'username_too_short':
          return RegisterResult.usernameTooShort;
        case 'password_too_short':
          return RegisterResult.passwordTooShort;
        default:
          return RegisterResult.networkError;
      }
    } catch (_) {
      return RegisterResult.networkError;
    }
  }

  /// 登录；区分失败原因供界面提示
  Future<LoginResult> login(String username, String password) async {
    final name = username.trim();
    if (name.isEmpty || password.isEmpty) return LoginResult.emptyInput;

    try {
      final user = await _api.login(name, password);
      _applyLoggedIn(user.userId, user.username, password);
      await _saveCredentials(name, password);
      return LoginResult.success;
    } on AuthException catch (e) {
      switch (e.code) {
        case 'user_not_found':
          return LoginResult.userNotFound;
        case 'wrong_password':
          return LoginResult.wrongPassword;
        default:
          return LoginResult.networkError;
      }
    } catch (_) {
      return LoginResult.networkError;
    }
  }

  Future<void> logout() async {
    _currentUserId = null;
    _currentUsername = null;
    _currentPassword = null;
    notifyListeners();
    await _clearCredentials();
  }

  /// 校验当前登录用户的密码（用于编辑档案等二次确认场景）
  bool verifyPassword(String password) {
    return _currentPassword != null && password == _currentPassword;
  }

  // --------------- private ---------------

  void _applyLoggedIn(String userId, String username, String password) {
    _currentUserId = userId;
    _currentUsername = username;
    _currentPassword = password;
    notifyListeners();
  }

  Future<void> _saveCredentials(String username, String password) async {
    final p = await SharedPreferences.getInstance();
    await p.setString(_kSavedUser, username);
    await p.setString(_kSavedPass, password);
  }

  Future<void> _clearCredentials() async {
    final p = await SharedPreferences.getInstance();
    await p.remove(_kSavedUser);
    await p.remove(_kSavedPass);
  }
}
