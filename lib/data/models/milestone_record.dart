class MilestoneRecord {
  final String id;
  final DateTime achievedDate;

  const MilestoneRecord({required this.id, required this.achievedDate});

  Map<String, dynamic> toJson() => {
        'id': id,
        'achievedDate': achievedDate.toIso8601String(),
      };

  factory MilestoneRecord.fromJson(Map<String, dynamic> j) => MilestoneRecord(
        id: j['id'] as String,
        achievedDate: DateTime.parse(j['achievedDate'] as String),
      );
}
