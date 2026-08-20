import 'dart:math' as math;

import '../../data/models/child_profile.dart';
import '../../data/models/growth_point.dart';

/// 世卫组织（WHO）0–24 个月儿童生长标准 **中位数（P50）** 参考值
/// 及适龄喂养、生长监测摘要。个体差异大，仅供参考，不能替代医疗诊断。
///
/// 数值来源：WHO Child Growth Standards（2006），体重/身长按年龄。
/// App 内为按月插值的简化实现。
class WhoHomeSummary {
  const WhoHomeSummary({
    required this.ageMonthsExact,
    required this.displayAgeLabel,
    required this.medianWeightKg,
    required this.medianLengthCm,
    required this.feedingBullets,
    required this.growthBullets,
    this.weightCompareLine,
    this.lengthCompareLine,
  });

  final double ageMonthsExact;
  final String displayAgeLabel;
  final double medianWeightKg;
  final double medianLengthCm;
  final List<String> feedingBullets;
  final List<String> growthBullets;
  final String? weightCompareLine;
  final String? lengthCompareLine;
}

class WhoGrowthStandards {
  WhoGrowthStandards._();

  /// 男孩体重（kg）P50，索引 = 满 [0..24] 月
  static const List<double> _boyWeight = [
    3.35, 4.47, 5.57, 6.38, 7.00, 7.51, 7.93, 8.29, 8.62, 8.90, 9.16, 9.39,
    9.61, 9.82, 10.02, 10.20, 10.38, 10.54, 10.70, 10.86, 11.01, 11.15, 11.29,
    11.43, 12.47,
  ];

  /// 女孩体重（kg）P50
  static const List<double> _girlWeight = [
    3.23, 4.19, 5.13, 5.85, 6.42, 6.90, 7.30, 7.64, 7.95, 8.24, 8.51, 8.76,
    9.00, 9.22, 9.44, 9.65, 9.86, 10.06, 10.25, 10.44, 10.63, 10.81, 10.99,
    11.16, 11.54,
  ];

  /// 男孩身长（cm）P50
  static const List<double> _boyLength = [
    49.9, 54.7, 58.4, 61.4, 63.9, 65.9, 67.6, 69.2, 70.6, 71.8, 73.1, 74.3,
    75.7, 76.8, 77.9, 78.9, 79.9, 80.8, 81.6, 82.4, 83.2, 83.9, 84.5, 86.2,
    87.1,
  ];

  /// 女孩身长（cm）P50
  static const List<double> _girlLength = [
    49.1, 53.7, 57.1, 59.8, 62.1, 64.0, 65.7, 67.3, 68.7, 69.9, 71.1, 72.2,
    73.4, 74.4, 75.4, 76.3, 77.2, 78.0, 78.8, 79.5, 80.2, 80.9, 81.5, 82.1,
    85.7,
  ];

  static double _interp(List<double> table, double months) {
    final m = months.clamp(0.0, 24.0);
    final i0 = m.floor();
    final i1 = math.min(m.ceil(), 24);
    if (i0 >= i1) return table[i0];
    final t = m - i0;
    return table[i0] + (table[i1] - table[i0]) * t;
  }

  // ---- 百分位参考曲线 ----
  //
  // WHO 官方使用 LMS 法生成各百分位曲线。为避免内置 20 张分表，这里以
  // 「中位数(P50) × 常数变异系数(CV) 的正态近似」派生其余百分位：
  //   value(p) = M × (1 + z_p × CV)
  // 其中 CV 取婴幼儿期的经验值（体重≈0.13、身长≈0.035），与 WHO 官方
  // P3/P97 区间吻合良好。作为参考带展示足够，不用于临床判读。

  static const Map<int, double> _percentileZ = {
    25: -0.6745,
    50: 0.0,
    70: 0.5244,
    90: 1.2816,
    95: 1.6449,
  };

  /// 图表默认展示的参考百分位（由高到低，便于绘制填充带）
  static const List<int> chartPercentiles = [95, 90, 70, 50, 25];

  static const double _weightCv = 0.13;
  static const double _lengthCv = 0.035;

  /// 指定性别、月龄的体重 P50（kg）
  static double medianWeight(bool male, double months) =>
      _interp(male ? _boyWeight : _girlWeight, months);

  /// 指定性别、月龄的身长 P50（cm）
  static double medianLength(bool male, double months) =>
      _interp(male ? _boyLength : _girlLength, months);

  /// 体重百分位参考值（kg）
  static double weightAtPercentile(bool male, double months, int percentile) {
    final z = _percentileZ[percentile] ?? 0.0;
    return medianWeight(male, months) * (1 + z * _weightCv);
  }

  /// 身长百分位参考值（cm）
  static double lengthAtPercentile(bool male, double months, int percentile) {
    final z = _percentileZ[percentile] ?? 0.0;
    return medianLength(male, months) * (1 + z * _lengthCv);
  }

  /// 估算某体重相对同龄同性别的百分位标签（如「P25」「>P95」「<P25」「约 P60」）。
  /// 返回 null 表示超出可参考月龄范围。
  static String? estimateWeightPercentileLabel(
      bool male, double months, double weightKg) {
    if (months > 24.0) return null;
    return _percentileLabel(weightKg, medianWeight(male, months), _weightCv);
  }

  static String? estimateLengthPercentileLabel(
      bool male, double months, double lengthCm) {
    if (months > 24.0) return null;
    return _percentileLabel(lengthCm, medianLength(male, months), _lengthCv);
  }

  static String _percentileLabel(double value, double median, double cv) {
    final z = (value - median) / (median * cv);
    // 标准正态 CDF 近似（Zelen & Severo）
    final p = _normCdf(z) * 100;
    if (p >= 97) return '>P95';
    if (p <= 3) return '<P5';
    return '~P${p.round()}';
  }

  static double _normCdf(double z) {
    final t = 1 / (1 + 0.2316419 * z.abs());
    final d = 0.3989423 * math.exp(-z * z / 2);
    final prob = d *
        t *
        (0.3193815 +
            t * (-0.3565638 + t * (1.781478 + t * (-1.821256 + t * 1.330274))));
    return z > 0 ? 1 - prob : prob;
  }

  /// 自出生日起到 [on] 的月龄（小数）。超过 24 个月仍参与喂养文案，生长参考压至 24 月表中位数。
  static double ageMonths(DateTime birth, DateTime on) {
    final days = on.difference(birth).inMilliseconds / (1000 * 60 * 60 * 24);
    return (days / 30.4375).clamp(0.0, 36.0);
  }

  static WhoHomeSummary buildSummary({
    required ChildProfile child,
    required List<GrowthPoint> growthPoints,
    DateTime? asOf,
    bool zh = true,
  }) {
    final now = asOf ?? DateTime.now();
    final months = ageMonths(child.birthDate, now);
    final inBand = months <= 24.0;
    final displayM = months.floor().clamp(0, 24);
    final displayLabel = months < 1
        ? (zh ? '不足 1 个月' : 'Under 1 month')
        : months < 24
            ? (zh ? '约 $displayM 个月' : 'About $displayM months')
            : (zh ? '已满 24 个月（可参考幼儿阶段）' : 'Over 24 months (toddler stage)');

    final male = child.isMale;
    final wTable = male ? _boyWeight : _girlWeight;
    final lTable = male ? _boyLength : _girlLength;
    final medW = inBand ? _interp(wTable, months) : _interp(wTable, 24);
    final medL = inBand ? _interp(lTable, months) : _interp(lTable, 24);

    GrowthPoint? latestW;
    GrowthPoint? latestL;
    for (final p in growthPoints) {
      if (p.weightKg != null) {
        if (latestW == null || p.date.isAfter(latestW.date)) latestW = p;
      }
      if (p.heightCm != null) {
        if (latestL == null || p.date.isAfter(latestL.date)) latestL = p;
      }
    }

    String? wLine;
    String? lLine;
    if (latestW?.weightKg != null && inBand) {
      final ratio = latestW!.weightKg! / medW;
      if (ratio >= 0.92 && ratio <= 1.08) {
        wLine = zh
            ? '最近一次体重与 WHO 同龄体重中位数接近（个体差异正常）。'
            : 'The latest weight is close to the WHO median for this age (individual variation is normal).';
      } else if (ratio < 0.92) {
        wLine = zh
            ? '最近一次体重低于同龄中位数较多，建议持续记录曲线并在儿保门诊结合评估。'
            : 'The latest weight is well below the median for this age; keep tracking the curve and evaluate at a pediatric checkup.';
      } else {
        wLine = zh
            ? '最近一次体重高于同龄中位数较多，可结合身长/身材比例综合看待。'
            : 'The latest weight is well above the median for this age; consider it together with length/body proportions.';
      }
    }
    if (latestL?.heightCm != null && inBand) {
      final ratio = latestL!.heightCm! / medL;
      if (ratio >= 0.97 && ratio <= 1.03) {
        lLine = zh
            ? '最近一次身长/身高与 WHO 同龄身长中位数接近。'
            : 'The latest length/height is close to the WHO median for this age.';
      } else if (ratio < 0.97) {
        lLine = zh
            ? '最近一次身长/身高略低于同龄中位数，规律测量有助观察生长速度。'
            : 'The latest length/height is slightly below the median; regular measurement helps observe growth velocity.';
      } else {
        lLine = zh
            ? '最近一次身长/身高高于同龄中位数，多与遗传与营养有关，具体以医生解读为准。'
            : 'The latest length/height is above the median, often related to genetics and nutrition; defer to a doctor\'s reading.';
      }
    }

    return WhoHomeSummary(
      ageMonthsExact: months,
      displayAgeLabel: displayLabel,
      medianWeightKg: medW,
      medianLengthCm: medL,
      feedingBullets: feedingTipsForAge(months, zh: zh),
      growthBullets: _growthMonitoringForMonth(months, zh: zh),
      weightCompareLine: wLine,
      lengthCompareLine: lLine,
    );
  }

  /// WHO / UNICEF 导向的适龄喂养要点（0–36 月逻辑分段，与首页一致）
  static List<String> feedingTipsForAge(double m, {bool zh = true}) {
    if (m < 6) {
      return zh
          ? [
              '0–6 月：WHO 与 UNICEF 建议以母乳为主要营养来源；无法母乳时可选择适龄配方奶。',
              '按需喂养，观察尿量、精神、体重增长趋势，不必单次数值焦虑。',
            ]
          : [
              '0–6 months: WHO and UNICEF recommend breast milk as the main nutrition; use age-appropriate formula if breastfeeding is not possible.',
              'Feed on demand and watch urine output, alertness and weight trend rather than worrying about single readings.',
            ];
    }
    if (m < 9) {
      return zh
          ? [
              '约 6 个月起：在继续母乳/配方奶基础上，逐步添加富含铁的泥糊状辅食。',
              '一次引入一种新食物，观察耐受；保持奶量与辅食循序渐进。',
            ]
          : [
              'From ~6 months: while continuing breast milk/formula, gradually add iron-rich pureed solids.',
              'Introduce one new food at a time and watch tolerance; balance milk and solids gradually.',
            ];
    }
    if (m < 12) {
      return zh
          ? [
              '7–12 月：食物种类与质地可逐步丰富（泥糊→小颗粒），利于咀嚼与手眼协调。',
              '继续母乳/奶类；避免额外盐、糖及整粒坚果等呛噎风险高的食物。',
            ]
          : [
              '7–12 months: expand food variety and texture (puree → small pieces) to aid chewing and hand-eye coordination.',
              'Continue breast milk/dairy; avoid added salt, sugar and choking hazards such as whole nuts.',
            ];
    }
    if (m < 24) {
      return zh
          ? [
              '1–2 岁：与家人同桌、清淡少盐少糖，尽量规律三餐两点心；奶类为补充而非唯一主食。',
              '多样化蔬菜、蛋白、主食，培养自主进食；注意饮水与口腔卫生。',
            ]
          : [
              '1–2 years: eat with the family, keep it light on salt and sugar, aim for regular meals and snacks; dairy is a supplement, not the sole staple.',
              'Diversify vegetables, protein and staples, encourage self-feeding; mind hydration and oral hygiene.',
            ];
    }
    return zh
        ? ['已满 2 岁：继续均衡膳食与规律作息；奶类每日适量即可，以三餐为主。']
        : ['Over 2 years: keep a balanced diet and regular routine; a moderate amount of dairy daily, with three main meals.'];
  }

  static List<String> _growthMonitoringForMonth(double m, {bool zh = true}) {
    return zh
        ? [
            'WHO 标准为健康婴幼儿参照曲线：重视生长「速度」与「曲线走向」，单次测量误差常见。',
            '建议固定测量时段（如晨起空腹）、同一秤/尺，每月记录并与儿保图对照。',
            if (m > 24)
              '已超过 24 个月图表范围，可继续使用 App 记录，具体评价请以医疗机构生长曲线为准。',
          ]
        : [
            'WHO standards are reference curves for healthy children: focus on growth velocity and curve trend; single-measurement error is common.',
            'Measure at a fixed time (e.g., morning fasting) with the same scale/ruler, and record monthly against a growth chart.',
            if (m > 24)
              'Beyond the 24-month chart range you can keep recording in the app, but rely on a clinic growth curve for assessment.',
          ];
  }
}
