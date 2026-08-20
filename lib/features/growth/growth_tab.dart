import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/l10n/strings.dart';
import '../../core/who/who_growth_standards.dart';
import '../../data/models/child_profile.dart';
import '../../data/models/growth_point.dart';
import '../../providers/lilacare_store.dart';
import '../../shared/widgets/adaptive_dialogs.dart';

class GrowthTab extends StatelessWidget {
  const GrowthTab({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<LilaCareStore>();
    final points = store.growthPoints;
    final child = store.child;
    final s = S.of(context);
    final t = Theme.of(context);

    final withWeight = points.where((p) => p.weightKg != null).toList();

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
          sliver: SliverToBoxAdapter(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  s.growthCurve,
                  style: t.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
                ),
                FilledButton.tonalIcon(
                  onPressed: () => _openEditor(context, null),
                  icon: const Icon(Icons.add, size: 20),
                  label: Text(s.addMeasurement),
                ),
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
          sliver: SliverToBoxAdapter(
            child: (child == null || withWeight.length < 2)
                ? _EmptyChartHint(text: s.needTwoWeightPoints)
                : _PercentileChartCard(child: child, points: withWeight),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
          sliver: SliverToBoxAdapter(
            child: Text(s.history, style: t.textTheme.titleSmall?.copyWith(
              color: t.colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            )),
          ),
        ),
        if (points.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: Center(
              child: Text(
                s.noMeasurementData,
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
                  return _GrowthListItem(
                    point: p,
                    child: child,
                    onEdit: () => _openEditor(context, p),
                    onDelete: () => _confirmRemove(context, store, s, p),
                  );
                },
                childCount: points.length,
              ),
            ),
          ),
        const SliverToBoxAdapter(child: SizedBox(height: 24)),
      ],
    );
  }

  Future<void> _confirmRemove(
    BuildContext context,
    LilaCareStore store,
    S s,
    GrowthPoint p,
  ) async {
    final ok = await AdaptiveDialogs.confirm(
      context,
      title: s.deleteRecordConfirm,
      message: s.deleteRecordBody,
      confirmLabel: s.delete,
      cancelLabel: s.cancel,
      destructive: true,
    );
    if (ok) store.removeGrowth(p.id);
  }

  /// [existing] 为空表示新增，否则为编辑
  Future<void> _openEditor(BuildContext context, GrowthPoint? existing) async {
    final store = context.read<LilaCareStore>();
    final s = S.of(context);
    DateTime date = existing?.date ?? DateTime.now();
    final w = TextEditingController(text: existing?.weightKg?.toString() ?? '');
    final h = TextEditingController(text: existing?.heightCm?.toString() ?? '');
    final hc = TextEditingController(text: existing?.headCm?.toString() ?? '');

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
                  Text(
                    existing == null ? s.addMeasurement : s.editMeasurement,
                    style: Theme.of(ctx).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 16),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.event_outlined),
                    title: Text(s.date),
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
                    decoration: InputDecoration(labelText: s.weightKg),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: h,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(labelText: s.heightCm),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: hc,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(labelText: s.headCm),
                  ),
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: () async {
                      final wv = double.tryParse(w.text.replaceAll(',', '.'));
                      final hv = double.tryParse(h.text.replaceAll(',', '.'));
                      final hcv = double.tryParse(hc.text.replaceAll(',', '.'));
                      if (wv == null && hv == null && hcv == null) {
                        ScaffoldMessenger.of(ctx).showSnackBar(
                          SnackBar(content: Text(s.pleaseFillOne)),
                        );
                        return;
                      }
                      Navigator.pop(ctx);
                      try {
                        if (existing == null) {
                          await store.addGrowthPoint(
                            date: date, weightKg: wv, heightCm: hv, headCm: hcv,
                          );
                        } else {
                          await store.updateGrowthPoint(
                            id: existing.id,
                            date: date, weightKg: wv, heightCm: hv, headCm: hcv,
                          );
                        }
                        HapticFeedback.lightImpact();
                      } catch (e) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(s.saveFailed)),
                          );
                        }
                      }
                    },
                    child: Text(s.save),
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

class _EmptyChartHint extends StatelessWidget {
  const _EmptyChartHint({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Row(
          children: [
            Icon(Icons.insights_outlined, color: t.colorScheme.primary),
            const SizedBox(width: 12),
            Expanded(child: Text(text, style: t.textTheme.bodyMedium)),
          ],
        ),
      ),
    );
  }
}

class _GrowthListItem extends StatelessWidget {
  const _GrowthListItem({
    required this.point,
    required this.child,
    required this.onEdit,
    required this.onDelete,
  });

  final GrowthPoint point;
  final ChildProfile? child;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final s = S.of(context);
    final d = DateFormat('yyyy-MM-dd').format(point.date);

    final parts = <String>[
      if (point.weightKg != null) '${point.weightKg} kg',
      if (point.heightCm != null) '${point.heightCm} cm',
      if (point.headCm != null) '${s.headCircumference} ${point.headCm} cm',
    ];

    // 体重百分位徽标
    String? pctLabel;
    if (child != null && point.weightKg != null) {
      final months = WhoGrowthStandards.ageMonths(child!.birthDate, point.date);
      pctLabel = WhoGrowthStandards.estimateWeightPercentileLabel(
          child!.isMale, months, point.weightKg!);
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        title: Row(
          children: [
            Text(d),
            if (pctLabel != null) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: t.colorScheme.primaryContainer.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  pctLabel,
                  style: t.textTheme.labelSmall?.copyWith(
                    color: t.colorScheme.onPrimaryContainer,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ],
        ),
        subtitle: Text(parts.join(' · ')),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              tooltip: s.edit,
              onPressed: onEdit,
            ),
            IconButton(
              icon: Icon(Icons.delete_outline, color: t.colorScheme.error),
              tooltip: s.delete,
              onPressed: onDelete,
            ),
          ],
        ),
      ),
    );
  }
}

/// 各参考百分位的专属颜色，保证曲线与图例一一对应，便于区分 P90 / P50 等。
Color _percentileColor(int p) {
  switch (p) {
    case 95:
      return const Color(0xFFE57373); // 红
    case 90:
      return const Color(0xFFFFB74D); // 橙
    case 70:
      return const Color(0xFF81C784); // 绿
    case 50:
      return const Color(0xFF4DB6AC); // 青（中位数）
    case 25:
      return const Color(0xFF64B5F6); // 蓝
    default:
      return const Color(0xFF90A4AE);
  }
}

class _PercentileChartCard extends StatelessWidget {
  const _PercentileChartCard({required this.child, required this.points});

  final ChildProfile child;
  final List<GrowthPoint> points;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final s = S.of(context);
    final male = child.isMale;

    // X 轴用月龄（小数），便于与 WHO 曲线对齐
    final babySpots = <FlSpot>[];
    for (final p in points) {
      final m = WhoGrowthStandards.ageMonths(child.birthDate, p.date);
      babySpots.add(FlSpot(m, p.weightKg!));
    }
    babySpots.sort((a, b) => a.x.compareTo(b.x));

    final minX = math.max(0.0, babySpots.first.x - 1).floorToDouble();
    final maxX = math.min(24.0, babySpots.last.x + 1).ceilToDouble();

    // WHO 各百分位曲线（按 0.5 月步长采样）
    final refLines = <LineChartBarData>[];
    for (final pct in WhoGrowthStandards.chartPercentiles) {
      final spots = <FlSpot>[];
      for (double m = minX; m <= maxX + 0.001; m += 0.5) {
        spots.add(FlSpot(m, WhoGrowthStandards.weightAtPercentile(male, m, pct)));
      }
      final isMedian = pct == 50;
      final c = _percentileColor(pct);
      refLines.add(LineChartBarData(
        spots: spots,
        isCurved: true,
        color: c.withValues(alpha: isMedian ? 0.9 : 0.65),
        barWidth: isMedian ? 2.2 : 1.4,
        dotData: const FlDotData(show: false),
        dashArray: isMedian ? null : [5, 4],
      ));
    }

    // 宝宝实测曲线（醒目主色 + 数据点）
    final babyLine = LineChartBarData(
      spots: babySpots,
      isCurved: true,
      color: t.colorScheme.primary,
      barWidth: 3.5,
      dotData: FlDotData(
        show: true,
        getDotPainter: (spot, pct, bar, i) => FlDotCirclePainter(
          radius: 4,
          color: t.colorScheme.primary,
          strokeWidth: 2,
          strokeColor: t.colorScheme.surface,
        ),
      ),
      belowBarData: BarAreaData(
        show: true,
        color: t.colorScheme.primary.withValues(alpha: 0.08),
      ),
    );

    final allY = [
      ...babySpots.map((e) => e.y),
      WhoGrowthStandards.weightAtPercentile(male, maxX, 95),
      WhoGrowthStandards.weightAtPercentile(male, minX, 25),
    ];
    final minY = (allY.reduce(math.min) - 0.5).floorToDouble();
    final maxY = (allY.reduce(math.max) + 0.5).ceilToDouble();

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 16, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 8),
              child: Row(
                children: [
                  Icon(Icons.monitor_weight_outlined, size: 18, color: t.colorScheme.primary),
                  const SizedBox(width: 6),
                  Text(s.weightTrend, style: t.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                  const Spacer(),
                  Text(
                    male ? s.percentileForBoys : s.percentileForGirls,
                    style: t.textTheme.labelSmall?.copyWith(color: t.colorScheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 240,
              child: LineChart(
                LineChartData(
                  minX: minX,
                  maxX: maxX,
                  minY: minY,
                  maxY: maxY,
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    horizontalInterval: math.max(1, ((maxY - minY) / 4)).roundToDouble(),
                    getDrawingHorizontalLine: (v) => FlLine(
                      color: t.colorScheme.outlineVariant.withValues(alpha: 0.25),
                      strokeWidth: 1,
                    ),
                  ),
                  titlesData: FlTitlesData(
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 34,
                        getTitlesWidget: (v, m) => Text(
                          v.toStringAsFixed(0),
                          style: t.textTheme.labelSmall,
                        ),
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        interval: math.max(1, ((maxX - minX) / 6)).roundToDouble(),
                        getTitlesWidget: (v, m) => Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text('${v.toStringAsFixed(0)}m', style: t.textTheme.labelSmall),
                        ),
                      ),
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  lineTouchData: LineTouchData(
                    handleBuiltInTouches: true,
                    touchTooltipData: LineTouchTooltipData(
                      tooltipBgColor: t.colorScheme.inverseSurface,
                      getTooltipItems: (spots) => spots.map((spot) {
                        // 只对宝宝实测曲线（最后一条）给出富信息 tooltip
                        final isBaby = spot.barIndex == refLines.length;
                        if (!isBaby) return null;
                        final pct = WhoGrowthStandards.estimateWeightPercentileLabel(
                            male, spot.x, spot.y);
                        return LineTooltipItem(
                          '${spot.y.toStringAsFixed(2)} kg\n',
                          t.textTheme.labelMedium!.copyWith(
                            color: t.colorScheme.onInverseSurface,
                            fontWeight: FontWeight.w700,
                          ),
                          children: [
                            TextSpan(
                              text: '${spot.x.toStringAsFixed(1)}m'
                                  '${pct != null ? '  ·  $pct' : ''}',
                              style: t.textTheme.labelSmall!.copyWith(
                                color: t.colorScheme.onInverseSurface.withValues(alpha: 0.8),
                              ),
                            ),
                          ],
                        );
                      }).toList(),
                    ),
                  ),
                  lineBarsData: [...refLines, babyLine],
                ),
              ),
            ),
            const SizedBox(height: 12),
            _ChartLegend(male: male),
          ],
        ),
      ),
    );
  }
}

class _ChartLegend extends StatelessWidget {
  const _ChartLegend({required this.male});
  final bool male;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final s = S.of(context);
    return Wrap(
      spacing: 14,
      runSpacing: 6,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        _legendDot(t.colorScheme.primary, s.yourRecord, solid: true),
        for (final p in WhoGrowthStandards.chartPercentiles)
          _legendDot(_percentileColor(p), 'P$p', median: p == 50),
      ],
    );
  }

  Widget _legendDot(Color c, String label, {bool solid = false, bool median = false}) {
    return Builder(builder: (context) {
      final t = Theme.of(context);
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 14,
            height: solid || median ? 4 : 2.5,
            decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(2)),
          ),
          const SizedBox(width: 5),
          Text(
            label,
            style: t.textTheme.labelSmall?.copyWith(
              fontWeight: solid || median ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ],
      );
    });
  }
}
