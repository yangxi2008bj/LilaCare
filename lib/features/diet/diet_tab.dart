import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../data/models/diet_entry.dart';
import '../../providers/lilacare_store.dart';
import 'daily_diet_insights.dart';

class DietTab extends StatelessWidget {
  const DietTab({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<LilaCareStore>();
    final entries = store.dietEntries;
    final t = Theme.of(context);
    final fmt = DateFormat('M月d日 HH:mm');

    final insights = store.hasChild
        ? DailyDietInsightsBuilder.build(
            child: store.child!,
            allEntries: entries,
          )
        : null;

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
          sliver: SliverToBoxAdapter(
            child: Text(
              '饮食记录',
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
                      label: Text(type.label),
                      onPressed: () => _openAddDiet(context, type),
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
                '还没有记录\n母乳/配方奶请填写毫升数；其他类型可填文字描述',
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
                  final detail = _entryDetailLine(e);
                  return Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: t.colorScheme.primaryContainer,
                        child: Icon(
                          Icons.restaurant_menu,
                          color: t.colorScheme.onPrimaryContainer,
                        ),
                      ),
                      title: Text(e.type.label),
                      subtitle: Text(detail.isEmpty ? fmt.format(e.at) : '${fmt.format(e.at)} · $detail'),
                    ),
                  );
                },
                childCount: entries.length,
              ),
            ),
          ),
      ],
    );
  }

  /// 列表副标题中的「量」描述
  static String _entryDetailLine(DietEntry e) {
    if (e.type == DietMealType.breastMilk || e.type == DietMealType.formula) {
      if (e.amountMl != null) return '${e.amountMl} ml';
      if (e.note != null && e.note!.isNotEmpty) return e.note!;
      return '';
    }
    return e.note ?? '';
  }

  Future<void> _openAddDiet(BuildContext context, DietMealType type) async {
    final result = await showDialog<_DietAddResult>(
      context: context,
      builder: (ctx) => _DietAddDialog(mealType: type),
    );
    if (result == null || !context.mounted) return;
    await context.read<LilaCareStore>().addDiet(
          type: type,
          at: result.at,
          amountMl: result.amountMl,
          note: result.note,
        );
  }
}

class _DietAddResult {
  _DietAddResult({
    required this.at,
    this.amountMl,
    this.note,
  });

  final DateTime at;
  final int? amountMl;
  final String? note;
}

class _DietAddDialog extends StatefulWidget {
  const _DietAddDialog({required this.mealType});

  final DietMealType mealType;

  @override
  State<_DietAddDialog> createState() => _DietAddDialogState();
}

class _DietAddDialogState extends State<_DietAddDialog> {
  late DateTime _feedingAt;
  final _mlController = TextEditingController();
  final _noteController = TextEditingController();

  bool get _isMilk =>
      widget.mealType == DietMealType.breastMilk ||
      widget.mealType == DietMealType.formula;

  @override
  void initState() {
    super.initState();
    _feedingAt = DateTime.now();
  }

  @override
  void dispose() {
    _mlController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_isMilk) {
      final raw = _mlController.text.trim();
      if (raw.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('请填写奶量（毫升，仅数字）')),
        );
        return;
      }
      final ml = int.tryParse(raw);
      if (ml == null || ml <= 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('请输入大于 0 的整数毫升')),
        );
        return;
      }
      if (ml > 300) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('单次奶量通常不超过 300 ml，请确认后重新输入')),
        );
        return;
      }
      Navigator.pop(
        context,
        _DietAddResult(at: _feedingAt, amountMl: ml),
      );
      return;
    }

    final note = _noteController.text.trim();
    if (note.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('请填写食量描述，例如 半碗米粉、半根香蕉')),
      );
      return;
    }
    Navigator.pop(
      context,
      _DietAddResult(at: _feedingAt, note: note),
    );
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
    final dateFmt = DateFormat('yyyy年M月d日');
    final timeFmt = DateFormat('HH:mm');

    return AlertDialog(
      title: Text('添加 · ${widget.mealType.label}'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('进食时间', style: t.textTheme.titleSmall),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: _pickFeedingTime,
              icon: const Icon(Icons.schedule),
              label: Text('${dateFmt.format(_feedingAt)} ${timeFmt.format(_feedingAt)}'),
            ),
            const SizedBox(height: 20),
            if (_isMilk) ...[
              Text('奶量（ml）', style: t.textTheme.titleSmall),
              const SizedBox(height: 8),
              TextField(
                controller: _mlController,
                keyboardType: TextInputType.number,
                maxLength: 3,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _submit(),
                autofocus: true,
                decoration: const InputDecoration(
                  hintText: '仅填数字，例如 120（上限 300）',
                  counterText: '',
                  suffixText: 'ml',
                  border: OutlineInputBorder(),
                ),
              ),
            ] else ...[
              Text('食量说明', style: t.textTheme.titleSmall),
              const SizedBox(height: 8),
              TextField(
                controller: _noteController,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _submit(),
                autofocus: true,
                decoration: const InputDecoration(
                  hintText: '例如：半碗米粉、2 勺肉泥',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('取消'),
        ),
        FilledButton(
          onPressed: _submit,
          child: const Text('保存'),
        ),
      ],
    );
  }
}
