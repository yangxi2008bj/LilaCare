/// 成长记录模型（体重、身高、头围等）
class GrowthRecord {
  final String id;
  final String babyId;
  final DateTime date;
  final double? weight; // kg
  final double? height; // cm
  final double? headCircumference; // cm

  const GrowthRecord({
    required this.id,
    required this.babyId,
    required this.date,
    this.weight,
    this.height,
    this.headCircumference,
  });
}
