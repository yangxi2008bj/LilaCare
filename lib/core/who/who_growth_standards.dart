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

  /// 自出生日起到 [on] 的月龄（小数）。超过 24 个月仍参与喂养文案，生长参考压至 24 月表中位数。
  static double ageMonths(DateTime birth, DateTime on) {
    final days = on.difference(birth).inMilliseconds / (1000 * 60 * 60 * 24);
    return (days / 30.4375).clamp(0.0, 36.0);
  }

  static WhoHomeSummary buildSummary({
    required ChildProfile child,
    required List<GrowthPoint> growthPoints,
    DateTime? asOf,
  }) {
    final now = asOf ?? DateTime.now();
    final months = ageMonths(child.birthDate, now);
    final inBand = months <= 24.0;
    final displayM = months.floor().clamp(0, 24);
    final displayLabel = months < 1
        ? '不足 1 个月'
        : months < 24
            ? '约 $displayM 个月'
            : '已满 24 个月（可参考幼儿阶段）';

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
        wLine = '最近一次体重与 WHO 同龄体重中位数接近（个体差异正常）。';
      } else if (ratio < 0.92) {
        wLine = '最近一次体重低于同龄中位数较多，建议持续记录曲线并在儿保门诊结合评估。';
      } else {
        wLine = '最近一次体重高于同龄中位数较多，可结合身长/身材比例综合看待。';
      }
    }
    if (latestL?.heightCm != null && inBand) {
      final ratio = latestL!.heightCm! / medL;
      if (ratio >= 0.97 && ratio <= 1.03) {
        lLine = '最近一次身长/身高与 WHO 同龄身长中位数接近。';
      } else if (ratio < 0.97) {
        lLine = '最近一次身长/身高略低于同龄中位数，规律测量有助观察生长速度。';
      } else {
        lLine = '最近一次身长/身高高于同龄中位数，多与遗传与营养有关，具体以医生解读为准。';
      }
    }

    return WhoHomeSummary(
      ageMonthsExact: months,
      displayAgeLabel: displayLabel,
      medianWeightKg: medW,
      medianLengthCm: medL,
      feedingBullets: feedingTipsForAge(months),
      growthBullets: _growthMonitoringForMonth(months),
      weightCompareLine: wLine,
      lengthCompareLine: lLine,
    );
  }

  /// WHO / UNICEF 导向的适龄喂养要点（0–36 月逻辑分段，与首页一致）
  static List<String> feedingTipsForAge(double m) {
    if (m < 6) {
      return [
        '0–6 月：WHO 与 UNICEF 建议以母乳为主要营养来源；无法母乳时可选择适龄配方奶。',
        '按需喂养，观察尿量、精神、体重增长趋势，不必单次数值焦虑。',
      ];
    }
    if (m < 9) {
      return [
        '约 6 个月起：在继续母乳/配方奶基础上，逐步添加富含铁的泥糊状辅食。',
        '一次引入一种新食物，观察耐受；保持奶量与辅食循序渐进。',
      ];
    }
    if (m < 12) {
      return [
        '7–12 月：食物种类与质地可逐步丰富（泥糊→小颗粒），利于咀嚼与手眼协调。',
        '继续母乳/奶类；避免额外盐、糖及整粒坚果等呛噎风险高的食物。',
      ];
    }
    if (m < 24) {
      return [
        '1–2 岁：与家人同桌、清淡少盐少糖，尽量规律三餐两点心；奶类为补充而非唯一主食。',
        '多样化蔬菜、蛋白、主食，培养自主进食；注意饮水与口腔卫生。',
      ];
    }
    return [
      '已满 2 岁：继续均衡膳食与规律作息；奶类每日适量即可，以三餐为主。',
    ];
  }

  static List<String> _growthMonitoringForMonth(double m) {
    return [
      'WHO 标准为健康婴幼儿参照曲线：重视生长「速度」与「曲线走向」，单次测量误差常见。',
      '建议固定测量时段（如晨起空腹）、同一秤/尺，每月记录并与儿保图对照。',
      if (m > 24)
        '已超过 24 个月图表范围，可继续使用 App 记录，具体评价请以医疗机构生长曲线为准。',
    ];
  }
}
