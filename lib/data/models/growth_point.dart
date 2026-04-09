class GrowthPoint {
  final String id;
  final DateTime date;
  final double? weightKg;
  final double? heightCm;
  final double? headCm;

  const GrowthPoint({
    required this.id,
    required this.date,
    this.weightKg,
    this.heightCm,
    this.headCm,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'date': date.toIso8601String().split('T').first,
        'weightKg': weightKg,
        'heightCm': heightCm,
        'headCm': headCm,
      };

  factory GrowthPoint.fromJson(Map<String, dynamic> j) {
    return GrowthPoint(
      id: j['id'] as String,
      date: DateTime.parse(j['date'] as String),
      weightKg: (j['weightKg'] as num?)?.toDouble(),
      heightCm: (j['heightCm'] as num?)?.toDouble(),
      headCm: (j['headCm'] as num?)?.toDouble(),
    );
  }
}
