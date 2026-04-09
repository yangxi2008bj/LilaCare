class VaccinationRecord {
  final String vaccineId;
  final int dose;
  final DateTime dateGiven;

  const VaccinationRecord({
    required this.vaccineId,
    required this.dose,
    required this.dateGiven,
  });

  Map<String, dynamic> toJson() => {
        'vaccineId': vaccineId,
        'dose': dose,
        'dateGiven': dateGiven.toIso8601String(),
      };

  factory VaccinationRecord.fromJson(Map<String, dynamic> j) =>
      VaccinationRecord(
        vaccineId: j['vaccineId'] as String,
        dose: (j['dose'] as num).toInt(),
        dateGiven: DateTime.parse(j['dateGiven'] as String),
      );
}
