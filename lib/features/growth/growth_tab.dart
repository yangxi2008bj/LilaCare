import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../data/models/growth_point.dart';
import '../../providers/lilacare_store.dart';

class GrowthTab extends StatelessWidget {
  const GrowthTab({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<LilaCareStore>();
    final points = store.growthPoints;
    final t = Theme.of(context);

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
          sliver: SliverToBoxAdapter(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '生长曲线',
                  style: t.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
                ),
                FilledButton.tonal(
                  onPressed: () => _openAddSheet(context),
                  child: const Text('新增测量'),
                ),
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          sliver: SliverToBoxAdapter(
            child: points.length < 2
                ? Card(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        '至少 2 次有体重的记录即可看到趋势折线。\n'
                        '身高、头围可随时补充。',
                        style: t.textTheme.bodyMedium,
                      ),
                    ),
                  )
                : SizedBox(height: 220, child: _GrowthMiniChart(points: points)),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
          sliver: SliverToBoxAdapter(
            child: Text('历史', style: t.textTheme.titleSmall),
          ),
        ),
        if (points.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: Center(
              child: Text(
                '暂无测量数据',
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
                  final reversed = List<GrowthPoint>.from(points.reversed);
                  final p = reversed[i];
                  final d = DateFormat('yyyy-MM-dd').format(p.date);
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      title: Text(d),
                      subtitle: Text(
                        [
                          if (p.weightKg != null) '${p.weightKg} kg',
                          if (p.heightCm != null) '${p.heightCm} cm',
                          if (p.headCm != null) '头围 ${p.headCm} cm',
                        ].join(' · '),
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () => store.removeGrowth(p.id),
                      ),
                    ),
                  );
                },
                childCount: points.length,
              ),
            ),
          ),
      ],
    );
  }

  Future<void> _openAddSheet(BuildContext context) async {
    final store = context.read<LilaCareStore>();
    DateTime date = DateTime.now();
    final w = TextEditingController();
    final h = TextEditingController();
    final hc = TextEditingController();

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            left: 24,
            right: 24,
            top: 8,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: StatefulBuilder(
            builder: (ctx, setS) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('新增测量', style: Theme.of(ctx).textTheme.titleLarge),
                  const SizedBox(height: 16),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('日期'),
                    subtitle: Text(DateFormat('yyyy-MM-dd').format(date)),
                    onTap: () async {
                      final d = await showDatePicker(
                        context: ctx,
                        initialDate: date,
                        firstDate: DateTime(2020),
                        lastDate: DateTime.now(),
                      );
                      if (d != null) setS(() => date = d);
                    },
                  ),
                  TextField(
                    controller: w,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(labelText: '体重 (kg)'),
                  ),
                  TextField(
                    controller: h,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(labelText: '身高 (cm)'),
                  ),
                  TextField(
                    controller: hc,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(labelText: '头围 (cm)'),
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: () async {
                      final wv = double.tryParse(w.text.replaceAll(',', '.'));
                      final hv = double.tryParse(h.text.replaceAll(',', '.'));
                      final hcv = double.tryParse(hc.text.replaceAll(',', '.'));
                      if (wv == null && hv == null && hcv == null) {
                        ScaffoldMessenger.of(ctx).showSnackBar(
                          const SnackBar(content: Text('请至少填写一项')),
                        );
                        return;
                      }
                      await store.addGrowthPoint(
                        date: date,
                        weightKg: wv,
                        heightCm: hv,
                        headCm: hcv,
                      );
                      if (ctx.mounted) Navigator.pop(ctx);
                    },
                    child: const Text('保存'),
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }
}

class _GrowthMiniChart extends StatelessWidget {
  const _GrowthMiniChart({required this.points});

  final List<GrowthPoint> points;

  @override
  Widget build(BuildContext context) {
    final withW = points.where((p) => p.weightKg != null).toList();
    if (withW.length < 2) return const SizedBox.shrink();

    final spots = <FlSpot>[];
    for (var i = 0; i < withW.length; i++) {
      spots.add(FlSpot(i.toDouble(), withW[i].weightKg!));
    }
    final minY = spots.map((s) => s.y).reduce((a, b) => a < b ? a : b) - 0.5;
    final maxY = spots.map((s) => s.y).reduce((a, b) => a > b ? a : b) + 0.5;

    final t = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 16, 12, 8),
        child: LineChart(
          LineChartData(
            minY: minY,
            maxY: maxY,
            gridData: const FlGridData(show: false),
            titlesData: FlTitlesData(
              leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              rightTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: true, reservedSize: 36),
              ),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  getTitlesWidget: (v, m) {
                    final idx = v.round();
                    if (idx < 0 || idx >= withW.length) return const SizedBox.shrink();
                    return Text(
                      DateFormat('M/d').format(withW[idx].date),
                      style: t.textTheme.labelSmall,
                    );
                  },
                ),
              ),
            ),
            borderData: FlBorderData(show: false),
            lineBarsData: [
              LineChartBarData(
                spots: spots,
                isCurved: true,
                color: t.colorScheme.primary,
                barWidth: 3,
                dotData: const FlDotData(show: true),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
