import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/l10n/strings.dart';
import '../../data/models/diet_entry.dart';
import '../../providers/lilacare_store.dart';
import '../../providers/settings_store.dart';
import '../../shared/widgets/adaptive_dialogs.dart';
import 'daily_diet_insights.dart';

class DietTab extends StatelessWidget {
  const DietTab({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<LilaCareStore>();
    final entries = store.dietEntries;
    final s = S.of(context);
    final t = Theme.of(context);
    final fmt = DateFormat('M/d HH:mm');

    final insights = store.hasChild
        ? DailyDietInsightsBuilder.build(
            child: store.child!,
            allEntries: entries,
            zh: context.watch<SettingsStore>().isZh,
          )
        : null;

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
          sliver: SliverToBoxAdapter(
            child: Text(
              s.dietRecords,
              style: t.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
            ),
          ),
        ),
        if (insights != null)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
            sliver: SliverToBoxAdapter(
              child: DailyDietSummaryCard(insights: insights),
            ),
          ),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          sliver: SliverToBoxAdapter(
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: DietMealType.values
                  .map(
                    (type) => ActionChip(
                      avatar: Icon(_iconFor(type), size: 18),
                      label: Text(s.mealLabel(type.l10nName)),
                      onPressed: () => _openEditor(context, type: type),
                    ),
                  )
                  .toList(),
            ),
          ),
        ),
        const SliverPadding(padding: EdgeInsets.only(top: 16)),
        if (entries.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: Center(
              child: Text(
                s.dietHint,
                textAlign: TextAlign.center,
                style: t.textTheme.bodyLarge?.copyWith(color: t.colorScheme.outline),
              ),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, i) {
                  final e = entries[i];
                  return _DietListItem(
                    entry: e,
                    timeText: fmt.format(e.at),
                    detailText: _entryDetailLine(e),
                    onTap: () => _openEditor(context, existing: e),
                    onDelete: () => _confirmRemove(context, e),
                  );
                },
                childCount: entries.length,
              ),
            ),
          ),
        const SliverToBoxAdapter(child: SizedBox(height: 24)),
      ],
    );
  }

  static IconData _iconFor(DietMealType type) => switch (type) {
        DietMealType.breastMilk => Icons.child_friendly_outlined,
        DietMealType.formula => Icons.local_drink_outlined,
        DietMealType.solid => Icons.restaurant_menu,
        DietMealType.snack => Icons.cookie_outlined,
        DietMealType.water => Icons.water_drop_outlined,
      };

  /// 列表副标题中的「量」描述
  static String _entryDetailLine(DietEntry e) {
    if (e.type.isMilk) {
      if (e.amountMl != null) return '${e.amountMl} ml';
      if (e.note != null && e.note!.isNotEmpty) return e.note!;
      return '';
    }
    return e.note ?? '';
  }

  Future<void> _confirmRemove(BuildContext context, DietEntry e) async {
    final s = S.of(context);
    final store = context.read<LilaCareStore>();
    final ok = await AdaptiveDialogs.confirm(
      context,
      title: s.deleteRecordConfirm,
      message: s.deleteRecordBody,
      confirmLabel: s.delete,
      cancelLabel: s.cancel,
      destructive: true,
    );
    if (ok) await store.removeDiet(e.id);
  }

  /// 新增（传 [type]）或编辑（传 [existing]）
  Future<void> _openEditor(
    BuildContext context, {
    DietMealType? type,
    DietEntry? existing,
  }) async {
    final mealType = existing?.type ?? type!;
    final result = await showDialog<_DietEditResult>(
      context: context,
      builder: (ctx) => _DietEditDialog(mealType: mealType, existing: existing),
    );
    if (result == null || !context.mounted) return;
    final store = context.read<LilaCareStore>();
    final s = S.of(context);
    try {
      if (existing == null) {
        await store.addDiet(
          type: mealType,
          at: result.at,
          amountMl: result.amountMl,
          note: result.note,
        );
      } else {
        await store.updateDiet(
          id: existing.id,
          type: mealType,
          at: result.at,
          amountMl: result.amountMl,
          note: result.note,
        );
      }
      HapticFeedback.lightImpact();
    } catch (e) {
      if (context.mounted) {
        HapticFeedback.heavyImpact();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(s.saveFailed)),
        );
      }
    }
  }
}

class _DietListItem extends StatelessWidget {
  const _DietListItem({
    required this.entry,
    required this.timeText,
    required this.detailText,
    required this.onTap,
    required this.onDelete,
  });

  final DietEntry entry;
  final String timeText;
  final String detailText;
  final VoidCallback onTap;
  final Future<void> Function() onDelete;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final s = S.of(context);

    return Dismissible(
      key: ValueKey(entry.id),
      direction: DismissDirection.endToStart,
      background: Container(
        margin: const EdgeInsets.only(bottom: 10),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        decoration: BoxDecoration(
          color: t.colorScheme.errorContainer,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Icon(Icons.delete_outline, color: t.colorScheme.onErrorContainer),
      ),
      confirmDismiss: (_) async {
        // 复用统一确认弹窗；确认后由回调删除并返回 true
        final store = context.read<LilaCareStore>();
        final ok = await AdaptiveDialogs.confirm(
          context,
          title: s.deleteRecordConfirm,
          message: s.deleteRecordBody,
          confirmLabel: s.delete,
          cancelLabel: s.cancel,
          destructive: true,
        );
        if (ok) await store.removeDiet(entry.id);
        return ok;
      },
      child: Card(
        margin: const EdgeInsets.only(bottom: 10),
        child: ListTile(
          onTap: onTap,
          leading: CircleAvatar(
            backgroundColor: t.colorScheme.primaryContainer,
            child: Icon(
              DietTab._iconFor(entry.type),
              color: t.colorScheme.onPrimaryContainer,
            ),
          ),
          title: Text(s.mealLabel(entry.type.l10nName)),
          subtitle: Text(detailText.isEmpty ? timeText : '$timeText · $detailText'),
          trailing: Icon(Icons.chevron_right, color: t.colorScheme.outline),
        ),
      ),
    );
  }
}

class _DietEditResult {
  _DietEditResult({required this.at, this.amountMl, this.note});
  final DateTime at;
  final int? amountMl;
  final String? note;
}

class _DietEditDialog extends StatefulWidget {
  const _DietEditDialog({required this.mealType, this.existing});

  final DietMealType mealType;
  final DietEntry? existing;

  @override
  State<_DietEditDialog> createState() => _DietEditDialogState();
}

class _DietEditDialogState extends State<_DietEditDialog> {
  late DateTime _feedingAt;
  late final TextEditingController _mlController;
  late final TextEditingController _noteController;

  bool get _isMilk => widget.mealType.isMilk;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _feedingAt = e?.at ?? DateTime.now();
    _mlController = TextEditingController(text: e?.amountMl?.toString() ?? '');
    _noteController = TextEditingController(text: e?.note ?? '');
  }

  @override
  void dispose() {
    _mlController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _submit() {
    final s = S.of(context);
    if (_isMilk) {
      final raw = _mlController.text.trim();
      if (raw.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(s.pleaseFillMilkAmount)),
        );
        return;
      }
      final ml = int.tryParse(raw);
      if (ml == null || ml <= 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(s.pleaseFillPositiveMilkAmount)),
        );
        return;
      }
      if (ml > 300) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(s.milkAmountTooLarge)),
        );
        return;
      }
      Navigator.pop(context, _DietEditResult(at: _feedingAt, amountMl: ml));
      return;
    }

    final note = _noteController.text.trim();
    if (note.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(s.pleaseFillFoodAmount)),
      );
      return;
    }
    Navigator.pop(context, _DietEditResult(at: _feedingAt, note: note));
  }

  Future<void> _pickFeedingTime() async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime(_feedingAt.year, _feedingAt.month, _feedingAt.day),
      firstDate: DateTime.now().subtract(const Duration(days: 400)),
      lastDate: DateTime.now(),
    );
    if (!mounted || date == null) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: _feedingAt.hour, minute: _feedingAt.minute),
    );
    if (!mounted || time == null) return;

    setState(() {
      _feedingAt = DateTime(date.year, date.month, date.day, time.hour, time.minute);
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final s = S.of(context);
    final dateFmt = DateFormat('yyyy-MM-dd');
    final timeFmt = DateFormat('HH:mm');
    final label = s.mealLabel(widget.mealType.l10nName);

    return AlertDialog(
      title: Text('${widget.existing == null ? s.addDietRecordFor : s.editDietRecordFor}$label'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(s.feedingTime, style: t.textTheme.titleSmall),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: _pickFeedingTime,
              icon: const Icon(Icons.schedule),
              label: Text('${dateFmt.format(_feedingAt)} ${timeFmt.format(_feedingAt)}'),
            ),
            const SizedBox(height: 20),
            if (_isMilk) ...[
              Text(s.milkAmount, style: t.textTheme.titleSmall),
              const SizedBox(height: 8),
              TextField(
                controller: _mlController,
                keyboardType: TextInputType.number,
                maxLength: 3,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _submit(),
                autofocus: widget.existing == null,
                decoration: InputDecoration(
                  hintText: s.milkAmountHint,
                  counterText: '',
                  suffixText: 'ml',
                  border: const OutlineInputBorder(),
                ),
              ),
            ] else ...[
              Text(s.foodAmountDesc, style: t.textTheme.titleSmall),
              const SizedBox(height: 8),
              TextField(
                controller: _noteController,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _submit(),
                autofocus: widget.existing == null,
                decoration: InputDecoration(
                  hintText: s.foodAmountHint,
                  border: const OutlineInputBorder(),
                ),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(s.cancel),
        ),
        FilledButton(
          onPressed: _submit,
          child: Text(s.save),
        ),
      ],
    );
  }
}
