import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/l10n/strings.dart';
import '../../core/who/vaccination_schedule.dart';
import '../../providers/lilacare_store.dart';
import '../../providers/settings_store.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsStore>();
    final store = context.watch<LilaCareStore>();
    final s = S.of(context);
    final t = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(s.settingsTitle),
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => context.pop()),
      ),
      body: ListView(
        children: [
          // ---- General ----
          _Section(title: s.general, children: [
            SwitchListTile(
              secondary: const Icon(Icons.notifications_outlined),
              title: Text(s.reminders),
              subtitle: Text(s.remindersDesc),
              value: settings.reminders,
              onChanged: (v) => settings.setReminders(v),
            ),
            ListTile(
              leading: const Icon(Icons.language),
              title: Text(s.language),
              subtitle: Text(settings.isZh ? s.chinese : s.english),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _pickLanguage(context, settings, s),
            ),
            ListTile(
              leading: const Icon(Icons.dark_mode_outlined),
              title: Text(s.darkMode),
              subtitle: Text(_themeModeLabel(settings.themeMode, s)),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _pickThemeMode(context, settings, s),
            ),
          ]),

          // ---- Reminders preview ----
          if (settings.reminders && store.hasChild) ...[
            _Section(title: s.upcomingReminders, children: [
              ..._buildReminderTiles(context, store, s, t),
            ]),
          ],

          // ---- Data ----
          _Section(title: s.data, children: [
            ListTile(
              leading: const Icon(Icons.backup),
              title: Text(s.backup),
              subtitle: Text(s.backupDesc),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {},
            ),
            ListTile(
              leading: const Icon(Icons.restore),
              title: Text(s.restore),
              subtitle: Text(s.restoreDesc),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {},
            ),
          ]),

          // ---- About ----
          _Section(title: s.about, children: [
            ListTile(
              leading: const Icon(Icons.info_outline),
              title: Text(s.aboutApp),
              subtitle: const Text('v1.0.0'),
              onTap: () {},
            ),
            ListTile(
              leading: const Icon(Icons.privacy_tip_outlined),
              title: Text(s.privacy),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {},
            ),
          ]),
        ],
      ),
    );
  }

  // ---- Reminder tiles ----

  List<Widget> _buildReminderTiles(BuildContext context, LilaCareStore store, S s, ThemeData t) {
    final child = store.child!;
    final isZh = context.read<SettingsStore>().isZh;
    final fmt = DateFormat(isZh ? 'M月d日' : 'MMM d');
    final now = DateTime.now();

    final vacReminders = NipSchedule.upcomingVaccines(child.birthDate, store.completedVaccineDoseKeys);
    final ckReminders = NipSchedule.upcomingCheckups(child.birthDate, store.completedCheckupIds);

    if (vacReminders.isEmpty && ckReminders.isEmpty) {
      return [
        ListTile(
          leading: Icon(Icons.check_circle_outline, color: Colors.green[400]),
          title: Text(s.noUpcoming),
        ),
      ];
    }

    final tiles = <Widget>[];
    for (final r in vacReminders) {
      final name = isZh ? r.vaccine.nameZh : r.vaccine.nameEn;
      final doseLabel = s.doseN.replaceAll('%d', '${r.dose.dose}');
      final overdue = r.dueDate.isBefore(now);
      tiles.add(ListTile(
        leading: Icon(Icons.vaccines, color: overdue ? t.colorScheme.error : t.colorScheme.primary),
        title: Text('$name · $doseLabel'),
        subtitle: Text('${overdue ? s.overdue : s.upcoming} · ${fmt.format(r.dueDate)}'),
      ));
    }
    for (final c in ckReminders) {
      final name = isZh ? c.nameZh : c.nameEn;
      final due = child.birthDate.add(Duration(days: c.ageDays));
      final overdue = due.isBefore(now);
      tiles.add(ListTile(
        leading: Icon(Icons.medical_services_outlined,
            color: overdue ? t.colorScheme.error : t.colorScheme.secondary),
        title: Text(name),
        subtitle: Text('${overdue ? s.overdue : s.upcoming} · ${fmt.format(due)}'),
      ));
    }
    return tiles;
  }

  // ---- Dialogs ----

  String _themeModeLabel(ThemeMode mode, S s) => switch (mode) {
        ThemeMode.system => s.followSystem,
        ThemeMode.light => s.lightMode,
        ThemeMode.dark => s.darkModeOn,
      };

  Future<void> _pickThemeMode(BuildContext context, SettingsStore settings, S s) async {
    final mode = await showDialog<ThemeMode>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: Text(s.darkMode),
        children: [
          _radio(ctx, s.followSystem, ThemeMode.system, settings.themeMode),
          _radio(ctx, s.lightMode, ThemeMode.light, settings.themeMode),
          _radio(ctx, s.darkModeOn, ThemeMode.dark, settings.themeMode),
        ],
      ),
    );
    if (mode != null) await settings.setThemeMode(mode);
  }

  Future<void> _pickLanguage(BuildContext context, SettingsStore settings, S s) async {
    final locale = await showDialog<Locale>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: Text(s.language),
        children: [
          SimpleDialogOption(
            onPressed: () => Navigator.pop(ctx, const Locale('zh')),
            child: ListTile(
              title: const Text('简体中文'),
              trailing: settings.isZh ? const Icon(Icons.check, color: Colors.green) : null,
            ),
          ),
          SimpleDialogOption(
            onPressed: () => Navigator.pop(ctx, const Locale('en')),
            child: ListTile(
              title: const Text('English'),
              trailing: !settings.isZh ? const Icon(Icons.check, color: Colors.green) : null,
            ),
          ),
        ],
      ),
    );
    if (locale != null) await settings.setLocale(locale);
  }

  Widget _radio(BuildContext ctx, String label, ThemeMode value, ThemeMode current) {
    return SimpleDialogOption(
      onPressed: () => Navigator.pop(ctx, value),
      child: ListTile(
        title: Text(label),
        trailing: value == current ? const Icon(Icons.check, color: Colors.green) : null,
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  final List<Widget> children;
  const _Section({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ),
        ...children,
      ],
    );
  }
}
