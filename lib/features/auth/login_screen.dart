import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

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
                  '0–2 岁饮食与生长记录\n登录后数据仅保存在本机，并按账号隔离',
                  style: t.textTheme.bodyMedium?.copyWith(
                    color: t.colorScheme.onSurfaceVariant,
                    height: 1.35,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),
                SegmentedButton<bool>(
                  segments: const [
                    ButtonSegment(value: false, label: Text('登录')),
                    ButtonSegment(value: true, label: Text('注册')),
                  ],
                  selected: {_register},
                  onSelectionChanged: (s) {
                    setState(() {
                      _register = s.first;
                      _pass2Ctrl.clear();
                    });
                  },
                ),
                const SizedBox(height: 24),
                TextField(
                  controller: _userCtrl,
                  textInputAction: TextInputAction.next,
                  autocorrect: false,
                  decoration: const InputDecoration(
                    labelText: '用户名',
                    hintText: '至少 2 个字',
                    prefixIcon: Icon(Icons.person_outline),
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
                    labelText: '密码',
                    hintText: '至少 4 位',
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
                    decoration: const InputDecoration(
                      labelText: '确认密码',
                      prefixIcon: Icon(Icons.lock_outline),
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
                      : Text(_register ? '注册并进入' : '登录'),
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

    final u = _userCtrl.text.trim();
    final p = _passCtrl.text;
    if (u.isEmpty || p.isEmpty) {
      _toast('请填写用户名和密码');
      return;
    }
    if (_register) {
      if (p != _pass2Ctrl.text) {
        _toast('两次密码不一致');
        return;
      }
    }

    setState(() => _busy = true);
    try {
      if (_register) {
        final err = await auth.register(u, p);
        if (!mounted) return;
        if (err != null) {
          _toast(err);
          return;
        }
        await data.loadForUser(auth.currentUserId!);
      } else {
        final ok = await auth.login(u, p);
        if (!mounted) return;
        if (!ok) {
          _toast('用户名或密码错误');
          return;
        }
        await data.loadForUser(auth.currentUserId!);
      }
      if (mounted) context.go('/');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _toast(String m) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));
  }
}
