import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/l10n/strings.dart';
import '../../providers/lilacare_store.dart';
import '../../providers/settings_store.dart';

class _Preset {
  final String id;
  final String zh;
  final String en;
  final IconData icon;
  const _Preset(this.id, this.zh, this.en, this.icon);
}

const _presets = <_Preset>[
  _Preset('first_smile', '第一次微笑', 'First Smile', Icons.sentiment_satisfied),
  _Preset('first_roll', '第一次翻身', 'First Roll Over', Icons.flip),
  _Preset('first_sit', '第一次坐立', 'First Sit Up', Icons.accessibility_new),
  _Preset('first_crawl', '第一次爬行', 'First Crawl', Icons.directions_run),
  _Preset('first_stand', '第一次站立', 'First Stand', Icons.straighten),
  _Preset('first_walk', '第一次走路', 'First Walk', Icons.directions_walk),
  _Preset('first_word', '第一次说话', 'First Word', Icons.record_voice_over),
];

class MilestonesScreen extends StatelessWidget {
  const MilestonesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<LilaCareStore>();
    final isZh = context.watch<SettingsStore>().isZh;
    final s = S.of(context);
    final t = Theme.of(context);
    final fmt = DateFormat(isZh ? 'yyyy年M月d日' : 'MMM d, yyyy');

    final customMs = store.milestones
        .where((m) => !_presets.any((p) => p.id == m.id) && !m.id.startsWith('ck_'))
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(s.milestonesTitle),
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => context.pop()),
        actions: [
          IconButton(icon: const Icon(Icons.add), onPressed: () => _addCustom(context, s)),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ..._presets.map((p) {
            final rec = store.milestoneFor(p.id);
            return _MilestoneTile(
              title: isZh ? p.zh : p.en,
              icon: p.icon,
              date: rec?.achievedDate,
              fmt: fmt,
              colorScheme: t.colorScheme,
              onTap: () => _toggle(context, store, p.id, rec?.achievedDate),
              onLongPress: rec != null ? () => _confirmRemove(context, store, p.id, s) : null,
            );
          }),
          ...customMs.map((m) {
            return _MilestoneTile(
              title: m.id,
              icon: Icons.star_outline,
              date: m.achievedDate,
              fmt: fmt,
              colorScheme: t.colorScheme,
              onTap: () => _toggle(context, store, m.id, m.achievedDate),
              onLongPress: () => _confirmRemove(context, store, m.id, s),
            );
          }),
        ],
      ),
    );
  }

  Future<void> _toggle(BuildContext context, LilaCareStore store, String id, DateTime? current) async {
    if (current != null) return;
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now().subtract(const Duration(days: 1100)),
      lastDate: DateTime.now(),
    );
    if (date != null) await store.setMilestone(id, date);
  }

  Future<void> _confirmRemove(BuildContext context, LilaCareStore store, String id, S s) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.delete),
        content: Text(isZh(context) ? '取消该里程碑记录？' : 'Remove this milestone record?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(s.cancel)),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(s.delete)),
        ],
      ),
    );
    if (ok == true) await store.removeMilestone(id);
  }

  bool isZh(BuildContext context) => context.read<SettingsStore>().isZh;

  Future<void> _addCustom(BuildContext context, S s) async {
    final ctrl = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.addMilestone),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          decoration: InputDecoration(hintText: s.milestoneName),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(s.cancel)),
          FilledButton(onPressed: () => Navigator.pop(ctx, ctrl.text.trim()), child: Text(s.save)),
        ],
      ),
    );
    if (name == null || name.isEmpty || !context.mounted) return;
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now().subtract(const Duration(days: 1100)),
      lastDate: DateTime.now(),
    );
    if (date != null && context.mounted) {
      await context.read<LilaCareStore>().setMilestone(name, date);
    }
  }
}

class _MilestoneTile extends StatelessWidget {
  final String title;
  final IconData icon;
  final DateTime? date;
  final DateFormat fmt;
  final ColorScheme colorScheme;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  const _MilestoneTile({
    required this.title,
    required this.icon,
    required this.date,
    required this.fmt,
    required this.colorScheme,
    required this.onTap,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final done = date != null;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        onTap: onTap,
        onLongPress: onLongPress,
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: done ? Colors.green.withValues(alpha: 0.2) : colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: done ? Colors.green : colorScheme.onSurfaceVariant),
        ),
        title: Text(title),
        subtitle: done ? Text(fmt.format(date!)) : null,
        trailing: done
            ? const Icon(Icons.check_circle, color: Colors.green)
            : Icon(Icons.radio_button_unchecked, color: Colors.grey[400]),
      ),
    );
  }
}
