import 'package:flutter/material.dart';

import '../../core/l10n/strings.dart';
import '../../core/who/who_growth_standards.dart';
import '../../data/models/child_profile.dart';
import '../../data/models/diet_entry.dart';

/// 某日饮食小结：客观汇总 + WHO 建议 + 结合记录的温和提示（非医疗结论）
class DailyDietInsights {
  const DailyDietInsights({
    required this.headline,
    required this.summaryLines,
    required this.whoTips,
    required this.experienceTips,
  });

  final String headline;
  final List<String> summaryLines;
  final List<String> whoTips;
  final List<String> experienceTips;
}

class DailyDietInsightsBuilder {
  DailyDietInsightsBuilder._();

  static DailyDietInsights build({
    required ChildProfile child,
    required List<DietEntry> allEntries,
    DateTime? forDay,
    bool zh = true,
  }) {
    final cal = forDay ?? DateTime.now();
    final dayStart = DateTime(cal.year, cal.month, cal.day);

    final today = allEntries.where((e) {
      final a = e.at;
      return a.year == dayStart.year && a.month == dayStart.month && a.day == dayStart.day;
    }).toList();

    final ageM = WhoGrowthStandards.ageMonths(child.birthDate, dayStart);
    final whoTips = WhoGrowthStandards.feedingTipsForAge(ageM, zh: zh);

    var breastN = 0;
    var breastMl = 0;
    var breastMissingMl = 0;
    var formulaN = 0;
    var formulaMl = 0;
    var formulaMissingMl = 0;
    var solidN = 0;
    var snackN = 0;
    var waterN = 0;

    for (final e in today) {
      switch (e.type) {
        case DietMealType.breastMilk:
          breastN++;
          if (e.amountMl != null) {
            breastMl += e.amountMl!;
          } else {
            breastMissingMl++;
          }
        case DietMealType.formula:
          formulaN++;
          if (e.amountMl != null) {
            formulaMl += e.amountMl!;
          } else {
            formulaMissingMl++;
          }
        case DietMealType.solid:
          solidN++;
        case DietMealType.snack:
          snackN++;
        case DietMealType.water:
          waterN++;
      }
    }

    final milkFeeds = breastN + formulaN;
    final totalMl = breastMl + formulaMl;

    final summary = <String>[];
    if (today.isEmpty) {
      summary.add(zh
          ? '今日尚未记录进餐；补记同样有助于回顾宝宝节奏。'
          : 'No meals logged today; adding them later also helps review the baby\'s rhythm.');
    } else {
      summary.add(zh
          ? '今日共 ${today.length} 次进食记录。'
          : '${today.length} feeding records today.');
      if (breastN > 0) {
        if (zh) {
          final mlPart = breastMl > 0 ? '合计约 $breastMl ml' : '';
          final miss = breastMissingMl > 0 ? '（$breastMissingMl 次未填毫升）' : '';
          summary.add('母乳 $breastN 次${mlPart.isNotEmpty ? '，$mlPart' : ''}$miss');
        } else {
          final mlPart = breastMl > 0 ? ', ~$breastMl ml total' : '';
          final miss = breastMissingMl > 0 ? ' ($breastMissingMl without ml)' : '';
          summary.add('Breast milk ×$breastN$mlPart$miss');
        }
      }
      if (formulaN > 0) {
        if (zh) {
          final mlPart = formulaMl > 0 ? '合计约 $formulaMl ml' : '';
          final miss = formulaMissingMl > 0 ? '（$formulaMissingMl 次未填毫升）' : '';
          summary.add('配方奶 $formulaN 次${mlPart.isNotEmpty ? '，$mlPart' : ''}$miss');
        } else {
          final mlPart = formulaMl > 0 ? ', ~$formulaMl ml total' : '';
          final miss = formulaMissingMl > 0 ? ' ($formulaMissingMl without ml)' : '';
          summary.add('Formula ×$formulaN$mlPart$miss');
        }
      }
      if (solidN > 0) summary.add(zh ? '辅食 $solidN 次' : 'Solid food ×$solidN');
      if (snackN > 0) summary.add(zh ? '点心 $snackN 次' : 'Snack ×$snackN');
      if (waterN > 0) summary.add(zh ? '饮水 / 稀释饮品 $waterN 次' : 'Water/drink ×$waterN');
      if (milkFeeds > 0 && totalMl > 0) {
        summary.add(zh
            ? '奶类合计约 $totalMl ml（母乳+配方，已填毫升部分）。'
            : 'Total milk ~$totalMl ml (breast + formula, from filled ml).');
      }
    }

    final exp = <String>[];
    if (today.isNotEmpty) {
      if (ageM < 6 && solidN > 0 && milkFeeds == 0) {
        exp.add(zh
            ? '该阶段 WHO 建议以母乳或配方奶为主营养；若已添加辅食，建议与儿保医生确认奶量是否仍充足。'
            : 'At this stage WHO recommends breast milk or formula as the main nutrition; if solids are introduced, confirm milk intake is still sufficient with your pediatrician.');
      }
      if (ageM >= 6 && ageM < 12 && milkFeeds > 0 && solidN == 0) {
        exp.add(zh
            ? '已过半岁可逐步丰富辅食；若宝宝已开始吃辅食，记得同步记录，便于观察多样化与耐受。'
            : 'Past 6 months you can gradually enrich solids; if the baby has started solids, log them too to track variety and tolerance.');
      }
      if (ageM >= 6 && solidN > 0 && milkFeeds == 0) {
        exp.add(zh
            ? '记录里今日未见奶类；若仍在喝奶阶段，可补记母乳/配方奶毫升数，方便看全天液体与能量来源。'
            : 'No milk logged today; if still in the milk stage, add breast/formula ml to track daily fluid and energy sources.');
      }
      if (milkFeeds > 0 && totalMl == 0 && (breastMissingMl + formulaMissingMl) > 0) {
        exp.add(zh
            ? '部分奶类记录未填写毫升，后续尽量填数字，小结和回顾会更准确。'
            : 'Some milk records lack ml; filling in numbers makes summaries and reviews more accurate.');
      }
      if (breastN >= 8 && ageM < 3) {
        exp.add(zh
            ? '哺乳次数较多在小月龄并不少见，可关注宝宝是否满足、大小便与妈妈休息；有疑问咨询哺乳指导或儿科。'
            : 'Frequent nursing is common at a young age; watch whether the baby is satisfied, diapers and mom\'s rest; consult a lactation advisor or pediatrician if unsure.');
      }
      if (today.length >= 8) {
        exp.add(zh
            ? '进食记录次数较多时，可与「少量多餐」区分看待，不必强求每餐吃完，以宝宝舒适为主。'
            : 'With many feeding records, view it as "small frequent meals"; no need to finish every meal—prioritize the baby\'s comfort.');
      }
      if (waterN > 3 && ageM < 6) {
        exp.add(zh
            ? '6 月龄前通常无需额外喂水（例外遵医嘱）；若主要为母乳/配方，请核对是否误选类型。'
            : 'Before 6 months extra water is usually unnecessary (exceptions per doctor\'s advice); if mostly breast/formula, check the type was not mis-selected.');
      }
    }
    if (exp.isEmpty && today.isNotEmpty) {
      exp.add(zh
          ? '保持记录习惯即可；生长曲线与精神状态往往比单日总量更能说明问题。'
          : 'Just keep the logging habit; growth curves and alertness often tell more than a single day\'s total.');
    }

    final ageLabel = zh
        ? (ageM < 24 ? '约 ${ageM.floor()} 个月龄段' : '2 岁以上')
        : (ageM < 24 ? '~${ageM.floor()} months' : 'over 2 years');
    final headline = zh
        ? '${dayStart.month}月${dayStart.day}日 · ${child.name}（$ageLabel）'
        : '${dayStart.month}/${dayStart.day} · ${child.name} ($ageLabel)';

    return DailyDietInsights(
      headline: headline,
      summaryLines: summary,
      whoTips: whoTips,
      experienceTips: exp,
    );
  }
}

/// 饮食页顶部：当日小结卡片
class DailyDietSummaryCard extends StatelessWidget {
  const DailyDietSummaryCard({super.key, required this.insights});

  final DailyDietInsights insights;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final s = S.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.today_outlined, color: t.colorScheme.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    s.todayDietSummary,
                    style: t.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              insights.headline,
              style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: 14),
            Text(s.recordOverview, style: t.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            ...insights.summaryLines.map((line) => _bullet(t, line, t.colorScheme.primary)),
            const SizedBox(height: 14),
            Text(s.whoTipsForAge, style: t.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            ...insights.whoTips.map((line) => _bullet(t, line, t.colorScheme.secondary)),
            const SizedBox(height: 14),
            Text(s.tipsFromTodayRecords, style: t.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            if (insights.experienceTips.isEmpty)
              Text(
                s.moreTipsHint,
                style: t.textTheme.bodyMedium?.copyWith(color: t.colorScheme.outline),
              )
            else
              ...insights.experienceTips.map((line) => _bullet(t, line, t.colorScheme.tertiary)),
            const SizedBox(height: 12),
            Text(
              s.dietSummaryDisclaimer,
              style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.outline, height: 1.35),
            ),
          ],
        ),
      ),
    );
  }

  static Widget _bullet(ThemeData t, String text, Color dotColor) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Icon(Icons.circle, size: 6, color: dotColor),
          ),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: t.textTheme.bodyMedium)),
        ],
      ),
    );
  }
}
