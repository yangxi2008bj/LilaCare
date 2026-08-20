import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/l10n/strings.dart';
import '../../providers/auth_store.dart';
import '../../providers/lilacare_store.dart';

/// 本地账号登录 / 注册（数据按用户分库存于本机）
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _userCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _pass2Ctrl = TextEditingController();
  bool _register = false;
  bool _busy = false;
  bool _obscure = true;

  @override
  void dispose() {
    _userCtrl.dispose();
    _passCtrl.dispose();
    _pass2Ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final s = S.of(context);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
              children: [
                const SizedBox(height: 24),
                Icon(Icons.child_care, size: 56, color: t.colorScheme.primary),
                const SizedBox(height: 16),
                Text(
                  'LilaCare',
                  style: t.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  s.loginTagline,
                  style: t.textTheme.bodyMedium?.copyWith(
                    color: t.colorScheme.onSurfaceVariant,
                    height: 1.35,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),
                SegmentedButton<bool>(
                  segments: [
                    ButtonSegment(value: false, label: Text(s.login)),
                    ButtonSegment(value: true, label: Text(s.register)),
                  ],
                  selected: {_register},
                  onSelectionChanged: (sel) {
                    // 切换登录/注册时清除上一次的错误提示
                    ScaffoldMessenger.of(context).clearSnackBars();
                    setState(() {
                      _register = sel.first;
                      _pass2Ctrl.clear();
                    });
                  },
                ),
                const SizedBox(height: 24),
                TextField(
                  controller: _userCtrl,
                  textInputAction: TextInputAction.next,
                  autocorrect: false,
                  decoration: InputDecoration(
                    labelText: s.username,
                    hintText: s.usernameHint,
                    prefixIcon: const Icon(Icons.person_outline),
                  ),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _passCtrl,
                  obscureText: _obscure,
                  textInputAction: _register ? TextInputAction.next : TextInputAction.done,
                  onSubmitted: (_) {
                    if (!_register) _submit();
                  },
                  decoration: InputDecoration(
                    labelText: s.password,
                    hintText: s.passwordHint,
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      icon: Icon(_obscure ? Icons.visibility_off : Icons.visibility),
                      onPressed: () => setState(() => _obscure = !_obscure),
                    ),
                  ),
                ),
                if (_register) ...[
                  const SizedBox(height: 14),
                  TextField(
                    controller: _pass2Ctrl,
                    obscureText: _obscure,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _submit(),
                    decoration: InputDecoration(
                      labelText: s.confirmPassword,
                      prefixIcon: const Icon(Icons.lock_outline),
                    ),
                  ),
                ],
                const SizedBox(height: 28),
                FilledButton(
                  onPressed: _busy ? null : _submit,
                  child: _busy
                      ? const SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(_register ? s.registerAndEnter : s.login),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _submit() async {
    final auth = context.read<AuthStore>();
    final data = context.read<LilaCareStore>();
    final s = S.of(context);

    final u = _userCtrl.text.trim();
    final p = _passCtrl.text;

    // 前置输入校验，给出具体提示
    if (u.isEmpty && p.isEmpty) {
      _toast(s.enterUserAndPass);
      return;
    }
    if (u.isEmpty) {
      _toast(s.enterUsername);
      return;
    }
    if (p.isEmpty) {
      _toast(s.enterPassword);
      return;
    }
    if (_register) {
      if (u.length < 2) {
        _toast(s.usernameTooShort);
        return;
      }
      if (p.length < 4) {
        _toast(s.passwordTooShort);
        return;
      }
      if (_pass2Ctrl.text.isEmpty) {
        _toast(s.enterPasswordAgain);
        return;
      }
      if (p != _pass2Ctrl.text) {
        _toast(s.passwordMismatch);
        return;
      }
    }

    setState(() => _busy = true);
    try {
      if (_register) {
        final result = await auth.register(u, p);
        if (!mounted) return;
        if (result != RegisterResult.success) {
          _handleRegisterFailure(result);
          return;
        }
        await data.loadForUser(auth.currentUserId!);
      } else {
        final result = await auth.login(u, p);
        if (!mounted) return;
        if (result != LoginResult.success) {
          _handleLoginFailure(result);
          return;
        }
        await data.loadForUser(auth.currentUserId!);
      }
      if (mounted) {
        // 成功跳转前清除残留的错误提示，避免 SnackBar 跨页面残留
        ScaffoldMessenger.of(context).clearSnackBars();
        context.go('/');
      }
    } catch (e) {
      if (mounted) _toast(S.of(context).operationFailed);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// 针对不同登录失败原因给出友好提示
  void _handleLoginFailure(LoginResult result) {
    final s = S.of(context);
    switch (result) {
      case LoginResult.emptyInput:
        _toast(s.enterUserAndPass);
        break;
      case LoginResult.userNotFound:
        _toast(
          s.userNotFound,
          action: SnackBarAction(
            label: s.goRegister,
            onPressed: () => setState(() {
              _register = true;
              _pass2Ctrl.clear();
            }),
          ),
        );
        break;
      case LoginResult.wrongPassword:
        _toast(s.wrongPassword);
        break;
      case LoginResult.networkError:
        _toast(s.networkError);
        break;
      case LoginResult.success:
        break;
    }
  }

  /// 针对不同注册失败原因给出友好提示
  void _handleRegisterFailure(RegisterResult result) {
    final s = S.of(context);
    switch (result) {
      case RegisterResult.usernameTooShort:
        _toast(s.usernameTooShortRetry);
        break;
      case RegisterResult.passwordTooShort:
        _toast(s.passwordTooShortRetry);
        break;
      case RegisterResult.usernameTaken:
        _toast(
          s.usernameTaken,
          action: SnackBarAction(
            label: s.goLogin,
            onPressed: () => setState(() {
              _register = false;
              _pass2Ctrl.clear();
            }),
          ),
        );
        break;
      case RegisterResult.networkError:
        _toast(s.networkError);
        break;
      case RegisterResult.success:
        break;
    }
  }

  void _toast(String m, {SnackBarAction? action}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(m), action: action));
  }
}
