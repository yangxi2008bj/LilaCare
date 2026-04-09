import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/who/who_growth_standards.dart';
import '../../providers/lilacare_store.dart';

class DashboardTab extends StatelessWidget {
  const DashboardTab({super.key, required this.onAddDiet, required this.onAddGrowth});

  final VoidCallback onAddDiet;
  final VoidCallback onAddGrowth;

  @override
  Widget build(BuildContext context) {
    final store = context.watch<LilaCareStore>();
    final child = store.child!;
    final age = _ageLabel(child.birthDate);
    final t = Theme.of(context);

    final todayDiet = store.dietEntries.where((e) {
      final n = DateTime.now();
      return e.at.year == n.year && e.at.month == n.month && e.at.day == n.day;
    }).length;

    final who = WhoGrowthStandards.buildSummary(
      child: child,
      growthPoints: store.growthPoints,
    );
    final sexLabel = child.isMale ? '男孩' : '女孩';

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '你好，${child.name}',
                  style: t.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 4),
                Text(
                  age,
                  style: t.textTheme.titleMedium?.copyWith(
                    color: t.colorScheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          sliver: SliverToBoxAdapter(
            child: _HeroCard(
              dietToday: todayDiet,
              growthCount: store.growthPoints.length,
              onDiet: onAddDiet,
              onGrowth: onAddGrowth,
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 6),
          sliver: SliverToBoxAdapter(
            child: Row(
              children: [
                Icon(Icons.health_and_safety_outlined, size: 22, color: t.colorScheme.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'WHO 生长与喂养摘要',
                    style: t.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          sliver: SliverToBoxAdapter(
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${who.displayAgeLabel} · $sexLabel · WHO 标准中位数（P50）',
                      style: t.textTheme.titleSmall?.copyWith(
                        color: t.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _MedTile(
                            icon: Icons.monitor_weight_outlined,
                            label: '体重参考',
                            value: '${who.medianWeightKg.toStringAsFixed(2)} kg',
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _MedTile(
                            icon: Icons.height,
                            label: '身长/身高参考',
                            value: '${who.medianLengthCm.toStringAsFixed(1)} cm',
                          ),
                        ),
                      ],
                    ),
                    if (who.weightCompareLine != null || who.lengthCompareLine != null) ...[
                      const SizedBox(height: 14),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: t.colorScheme.primaryContainer.withValues(alpha: 0.35),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '结合您的记录',
                              style: t.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600),
                            ),
                            if (who.weightCompareLine != null) ...[
                              const SizedBox(height: 6),
                              Text(who.weightCompareLine!, style: t.textTheme.bodyMedium),
                            ],
                            if (who.lengthCompareLine != null) ...[
                              const SizedBox(height: 6),
                              Text(who.lengthCompareLine!, style: t.textTheme.bodyMedium),
                            ],
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    Text('进食建议', style: t.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    ...who.feedingBullets.map(
                      (s) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: Icon(Icons.circle, size: 6, color: t.colorScheme.primary),
                            ),
                            const SizedBox(width: 10),
                            Expanded(child: Text(s, style: t.textTheme.bodyMedium)),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text('生长与测量', style: t.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    ...who.growthBullets.map(
                      (s) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: Icon(Icons.circle, size: 6, color: t.colorScheme.secondary),
                            ),
                            const SizedBox(width: 10),
                            Expanded(child: Text(s, style: t.textTheme.bodyMedium)),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '以上为科普性摘要，依据 WHO Child Growth Standards 中位数简化计算，不等同临床诊断。若担心生长或营养，请咨询儿科或儿保医生。',
                      style: t.textTheme.bodySmall?.copyWith(
                        color: t.colorScheme.outline,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
          sliver: SliverToBoxAdapter(
            child: Text(
              '小提示',
              style: t.textTheme.titleSmall?.copyWith(
                color: t.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          sliver: SliverToBoxAdapter(
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Text(
                  '坚持在「生长」里记测量、在「饮食」里打卡，曲线会更清晰；「洞察」里可生成文字解读。',
                  style: t.textTheme.bodyMedium,
                ),
              ),
            ),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 24)),
      ],
    );
  }

  static String _ageLabel(DateTime birth) {
    final now = DateTime.now();
    final days = now.difference(birth).inDays;
    if (days < 30) return '出生第 $days 天';
    final months = (days / 30.44).floor();
    if (months < 24) return '约 $months 个月';
    final y = months ~/ 12;
    final m = months % 12;
    return '约 $y 岁${m > 0 ? '$m 个月' : ''}';
  }
}

class _MedTile extends StatelessWidget {
  const _MedTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: t.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: t.colorScheme.primary),
          const SizedBox(height: 8),
          Text(label, style: t.textTheme.labelSmall),
          Text(value, style: t.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({
    required this.dietToday,
    required this.growthCount,
    required this.onDiet,
    required this.onGrowth,
  });

  final int dietToday;
  final int growthCount;
  final VoidCallback onDiet;
  final VoidCallback onGrowth;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            t.colorScheme.primary.withValues(alpha: 0.12),
            t.colorScheme.secondary.withValues(alpha: 0.12),
          ],
        ),
        border: Border.all(color: t.colorScheme.outlineVariant.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _StatChip(icon: Icons.restaurant, label: '今日进餐', value: '$dietToday 次'),
              const SizedBox(width: 12),
              _StatChip(icon: Icons.monitor_heart, label: '生长记录', value: '$growthCount 条'),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: FilledButton.tonalIcon(
                  onPressed: onDiet,
                  icon: const Icon(Icons.add),
                  label: const Text('记一笔饮食'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onGrowth,
                  icon: const Icon(Icons.straighten),
                  label: const Text('记生长'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  const _StatChip({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
        decoration: BoxDecoration(
          color: t.colorScheme.surface.withValues(alpha: 0.9),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Icon(icon, size: 20, color: t.colorScheme.primary),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: t.textTheme.labelSmall),
                  Text(value, style: t.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
