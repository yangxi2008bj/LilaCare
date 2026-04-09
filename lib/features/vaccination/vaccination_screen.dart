import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/l10n/strings.dart';
import '../../core/who/vaccination_schedule.dart';
import '../../providers/lilacare_store.dart';
import '../../providers/settings_store.dart';

class VaccinationScreen extends StatelessWidget {
  const VaccinationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<LilaCareStore>();
    final isZh = context.watch<SettingsStore>().isZh;
    final s = S.of(context);
    final t = Theme.of(context);
    final fmt = DateFormat(isZh ? 'yyyy年M月d日' : 'MMM d, yyyy');
    final birthDate = store.child?.birthDate;

    return Scaffold(
      appBar: AppBar(
        title: Text(s.vaccinationTitle),
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => context.pop()),
      ),
      body: !store.hasChild
          ? Center(child: Text(isZh ? '请先创建宝宝档案' : 'Create a baby profile first'))
          : ListView(
              padding: const EdgeInsets.all(16),
              children: NipSchedule.vaccines.map((v) {
                return _VaccineCard(
                  vaccine: v,
                  isZh: isZh,
                  fmt: fmt,
                  colorScheme: t.colorScheme,
                  birthDate: birthDate!,
                  store: store,
                  s: s,
                );
              }).toList(),
            ),
    );
  }
}

class _VaccineCard extends StatelessWidget {
  final VaccineInfo vaccine;
  final bool isZh;
  final DateFormat fmt;
  final ColorScheme colorScheme;
  final DateTime birthDate;
  final LilaCareStore store;
  final S s;

  const _VaccineCard({
    required this.vaccine,
    required this.isZh,
    required this.fmt,
    required this.colorScheme,
    required this.birthDate,
    required this.store,
    required this.s,
  });

  @override
  Widget build(BuildContext context) {
    final allDone = vaccine.doses.every((d) => store.vaccinationFor(vaccine.id, d.dose) != null);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ExpansionTile(
        leading: Icon(
          allDone ? Icons.verified : Icons.vaccines_outlined,
          color: allDone ? Colors.green : colorScheme.primary,
        ),
        title: Text(isZh ? vaccine.nameZh : vaccine.nameEn,
            style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(
          allDone
              ? (isZh ? '全部完成' : 'All done')
              : '${vaccine.doses.where((d) => store.vaccinationFor(vaccine.id, d.dose) != null).length}/${vaccine.doses.length}',
        ),
        children: vaccine.doses.map((d) {
          final rec = store.vaccinationFor(vaccine.id, d.dose);
          final dueDate = DateTime(birthDate.year, birthDate.month + d.recommendedAgeMonths, birthDate.day);
          final doseLabel = s.doseN.replaceAll('%d', '${d.dose}');
          final ageLabel = d.recommendedAgeMonths == 0
              ? (isZh ? '出生时' : 'At birth')
              : (isZh ? '${d.recommendedAgeMonths} 月龄' : '${d.recommendedAgeMonths}m');

          return ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 24),
            title: Text('$doseLabel · $ageLabel'),
            subtitle: rec != null
                ? Text('${s.recorded} · ${fmt.format(rec.dateGiven)}')
                : Text('${s.pending} · ${isZh ? '建议' : 'Due'} ${fmt.format(dueDate)}'),
            trailing: rec != null
                ? IconButton(
                    icon: const Icon(Icons.check_circle, color: Colors.green),
                    tooltip: s.removeRecord,
                    onPressed: () => store.removeVaccination(vaccine.id, d.dose),
                  )
                : IconButton(
                    icon: Icon(Icons.add_circle_outline, color: colorScheme.primary),
                    tooltip: s.tapToRecord,
                    onPressed: () => _pickDate(context, vaccine.id, d.dose),
                  ),
          );
        }).toList(),
      ),
    );
  }

  Future<void> _pickDate(BuildContext context, String vaccineId, int dose) async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: birthDate,
      lastDate: DateTime.now(),
    );
    if (date != null && context.mounted) {
      await context.read<LilaCareStore>().setVaccination(vaccineId, dose, date);
    }
  }
}
