import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/l10n/strings.dart';
import '../../core/who/who_growth_standards.dart';
import '../../providers/lilacare_store.dart';
import '../../providers/settings_store.dart';

class DashboardTab extends StatelessWidget {
  const DashboardTab({super.key, required this.onAddDiet, required this.onAddGrowth});

  final VoidCallback onAddDiet;
  final VoidCallback onAddGrowth;

  @override
  Widget build(BuildContext context) {
    final store = context.watch<LilaCareStore>();
    final child = store.child!;
    final s = S.of(context);
    final isZh = context.watch<SettingsStore>().isZh;
    final age = _ageLabel(child.birthDate, s);
    final t = Theme.of(context);

    final todayDiet = store.dietEntries.where((e) {
      final n = DateTime.now();
      return e.at.year == n.year && e.at.month == n.month && e.at.day == n.day;
    }).length;

    final who = WhoGrowthStandards.buildSummary(
      child: child,
      growthPoints: store.growthPoints,
      zh: isZh,
    );
    final sexLabel = child.isMale ? s.boy : s.girl;

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${s.hello}${child.name}',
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
              s: s,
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
                    s.whoSummaryTitle,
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
                      s.medianSubtitle(who.displayAgeLabel, sexLabel),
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
                            label: s.weightReference,
                            value: '${who.medianWeightKg.toStringAsFixed(2)} kg',
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _MedTile(
                            icon: Icons.height,
                            label: s.lengthReference,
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
                              s.withYourRecords,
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
                    Text(s.feedingSuggestions, style: t.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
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
                    Text(s.growthAndMeasurement, style: t.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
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
                      s.whoDisclaimer,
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
              s.tips,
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
                  s.dashboardTip,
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

  static String _ageLabel(DateTime birth, S s) {
    final now = DateTime.now();
    final days = now.difference(birth).inDays;
    if (days < 30) return s.bornDaysAgo(days);
    final months = (days / 30.44).floor();
    if (months < 24) return s.aboutMonths(months);
    final y = months ~/ 12;
    final m = months % 12;
    return s.aboutYears(y, m);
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
    required this.s,
  });

  final int dietToday;
  final int growthCount;
  final VoidCallback onDiet;
  final VoidCallback onGrowth;
  final S s;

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
              _StatChip(icon: Icons.restaurant, label: s.todayMeals, value: s.timesUnit(dietToday)),
              const SizedBox(width: 12),
              _StatChip(icon: Icons.monitor_heart, label: s.growthRecords, value: s.recordsUnit(growthCount)),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: FilledButton.tonalIcon(
                  onPressed: onDiet,
                  icon: const Icon(Icons.add),
                  label: Text(s.addDiet),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onGrowth,
                  icon: const Icon(Icons.straighten),
                  label: Text(s.addGrowth),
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
