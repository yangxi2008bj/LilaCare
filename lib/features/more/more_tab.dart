import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/l10n/strings.dart';
import '../../providers/auth_store.dart';
import '../../providers/lilacare_store.dart';

class MoreTab extends StatelessWidget {
  const MoreTab({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<LilaCareStore>();
    final auth = context.watch<AuthStore>();
    final t = Theme.of(context);
    final s = S.of(context);
    final username = auth.currentUsername ?? 'User';

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(s.more, style: t.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: 16),
        Card(
          child: ListTile(
            leading: const Icon(Icons.account_circle_outlined),
            title: Text(username),
            subtitle: Text(s.currentAccount),
          ),
        ),
        const SizedBox(height: 8),
        if (store.hasChild)
          Card(
            child: ListTile(
              leading: const Icon(Icons.child_care),
              title: Text(store.child!.name),
              subtitle: Text(s.babyProfile),
              trailing: const Icon(Icons.edit_outlined),
              onTap: () => _verifyThenEdit(context, s, auth),
            ),
          ),
        const SizedBox(height: 8),
        _tile(context, Icons.flag_outlined, s.milestones, () => context.push('/milestones')),
        _tile(context, Icons.vaccines_outlined, s.vaccination, () => context.push('/vaccination')),
        _tile(context, Icons.settings_outlined, s.settings, () => context.push('/settings')),
        const Divider(height: 32),
        ListTile(
          leading: const Icon(Icons.logout),
          title: Text(s.signOut),
          subtitle: Text(s.signOutDesc),
          onTap: () async {
            final ok = await showDialog<bool>(
              context: context,
              builder: (ctx) => AlertDialog(
                title: Text(s.signOutConfirm),
                content: Text(s.signOutBody),
                actions: [
                  TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(s.cancel)),
                  FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(s.signOut)),
                ],
              ),
            );
            if (ok == true && context.mounted) {
              context.read<LilaCareStore>().detachUser();
              await context.read<AuthStore>().logout();
              if (context.mounted) context.go('/login');
            }
          },
        ),
        ListTile(
          leading: Icon(Icons.delete_forever_outlined, color: t.colorScheme.error),
          title: Text(s.clearData, style: TextStyle(color: t.colorScheme.error)),
          subtitle: Text(s.clearDataDesc),
          onTap: () async {
            final ok = await showDialog<bool>(
              context: context,
              builder: (ctx) => AlertDialog(
                title: Text(s.clearDataConfirm),
                content: Text(s.clearDataBody),
                actions: [
                  TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(s.cancel)),
                  FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(s.clear)),
                ],
              ),
            );
            if (ok == true && context.mounted) {
              await context.read<LilaCareStore>().clearChild();
            }
          },
        ),
      ],
    );
  }

  void _verifyThenEdit(BuildContext context, S s, AuthStore auth) {
    showDialog<bool>(
      context: context,
      builder: (ctx) => _PasswordDialog(s: s, auth: auth),
    ).then((ok) {
      if (ok == true && context.mounted) {
        context.push('/baby-info');
      }
    });
  }

  Widget _tile(BuildContext context, IconData icon, String title, VoidCallback onTap) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(icon),
        title: Text(title),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}

class _PasswordDialog extends StatefulWidget {
  const _PasswordDialog({required this.s, required this.auth});

  final S s;
  final AuthStore auth;

  @override
  State<_PasswordDialog> createState() => _PasswordDialogState();
}

class _PasswordDialogState extends State<_PasswordDialog> {
  final _controller = TextEditingController();
  bool _obscure = true;
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final pw = _controller.text;
    if (pw.isEmpty) return;
    if (widget.auth.verifyPassword(pw)) {
      Navigator.pop(context, true);
    } else {
      setState(() => _error = widget.s.passwordWrong);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.s;
    return AlertDialog(
      title: Text(s.verifyPassword),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(s.verifyPasswordHint),
          const SizedBox(height: 16),
          TextField(
            controller: _controller,
            obscureText: _obscure,
            autofocus: true,
            onSubmitted: (_) => _submit(),
            decoration: InputDecoration(
              labelText: s.passwordLabel,
              errorText: _error,
              suffixIcon: IconButton(
                icon: Icon(_obscure ? Icons.visibility_off : Icons.visibility),
                onPressed: () => setState(() => _obscure = !_obscure),
              ),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(s.cancel),
        ),
        FilledButton(
          onPressed: _submit,
          child: Text(s.confirm),
        ),
      ],
    );
  }
}
