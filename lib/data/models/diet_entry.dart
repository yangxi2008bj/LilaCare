import '../../core/l10n/strings.dart';

/// 0–2 岁常见进餐类型
class DietEntry {
  final String id;
  final DateTime at;
  final DietMealType type;
  /// 母乳、配方奶：记录毫升数（结构化）
  final int? amountMl;
  /// 辅食、点心、水等：文字描述（旧数据仅从 [note] 迁移时可能仍有纯文本奶量）
  final String? note;

  const DietEntry({
    required this.id,
    required this.at,
    required this.type,
    this.amountMl,
    this.note,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'at': at.toIso8601String(),
        'type': type.name,
        if (amountMl != null) 'amountMl': amountMl,
        if (note != null && note!.isNotEmpty) 'note': note,
      };

  factory DietEntry.fromJson(Map<String, dynamic> j) {
    return DietEntry(
      id: j['id'] as String,
      at: DateTime.parse(j['at'] as String),
      type: DietMealType.values.byName(j['type'] as String),
      amountMl: j['amountMl'] != null ? (j['amountMl'] as num).round() : null,
      note: j['note'] as String?,
    );
  }
}

enum DietMealType {
  breastMilk,
  formula,
  solid,
  snack,
  water,
}

extension DietMealTypeL10n on DietMealType {
  /// 已废弃：仅作为无 context 场景的中文兜底。UI 请用 `S.of(context).mealLabel(...)`。
  String get label => switch (this) {
        DietMealType.breastMilk => '母乳',
        DietMealType.formula => '配方奶',
        DietMealType.solid => '辅食',
        DietMealType.snack => '点心',
        DietMealType.water => '水 / 稀释饮品',
      };

  bool get isMilk =>
      this == DietMealType.breastMilk || this == DietMealType.formula;

  /// 映射到 l10n 用的中立枚举
  DietMealTypeName get l10nName => switch (this) {
        DietMealType.breastMilk => DietMealTypeName.breastMilk,
        DietMealType.formula => DietMealTypeName.formula,
        DietMealType.solid => DietMealTypeName.solid,
        DietMealType.snack => DietMealTypeName.snack,
        DietMealType.water => DietMealTypeName.water,
      };
}
