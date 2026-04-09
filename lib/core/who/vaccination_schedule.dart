/// 中国 0–2 岁国家免疫规划 (NIP) 疫苗 + 常规儿保体检时间表
class VaccineInfo {
  final String id;
  final String nameZh;
  final String nameEn;
  final List<VaccineDose> doses;
  const VaccineInfo(this.id, this.nameZh, this.nameEn, this.doses);
}

class VaccineDose {
  final int dose;
  final int recommendedAgeMonths;
  const VaccineDose(this.dose, this.recommendedAgeMonths);
}

class CheckupInfo {
  final String id;
  final int ageDays;
  final String nameZh;
  final String nameEn;
  const CheckupInfo(this.id, this.ageDays, this.nameZh, this.nameEn);
}

class NipSchedule {
  NipSchedule._();

  static const vaccines = <VaccineInfo>[
    VaccineInfo('bcg', '卡介苗', 'BCG', [VaccineDose(1, 0)]),
    VaccineInfo('hepb', '乙肝疫苗', 'Hepatitis B', [
      VaccineDose(1, 0),
      VaccineDose(2, 1),
      VaccineDose(3, 6),
    ]),
    VaccineInfo('ipv_opv', '脊灰疫苗', 'Polio (IPV/bOPV)', [
      VaccineDose(1, 2),
      VaccineDose(2, 3),
      VaccineDose(3, 4),
    ]),
    VaccineInfo('dpt', '百白破疫苗', 'DPT', [
      VaccineDose(1, 3),
      VaccineDose(2, 4),
      VaccineDose(3, 5),
      VaccineDose(4, 18),
    ]),
    VaccineInfo('mr', '麻风疫苗', 'Measles-Rubella', [VaccineDose(1, 8)]),
    VaccineInfo('je_live', '乙脑减毒活疫苗', 'JE Live', [
      VaccineDose(1, 8),
      VaccineDose(2, 24),
    ]),
    VaccineInfo('mena', 'A 群流脑疫苗', 'MenA', [
      VaccineDose(1, 6),
      VaccineDose(2, 9),
    ]),
    VaccineInfo('mmr', '麻腮风疫苗', 'MMR', [VaccineDose(1, 18)]),
    VaccineInfo('hepa_live', '甲肝减毒活疫苗', 'Hep A Live', [VaccineDose(1, 18)]),
  ];

  static const checkups = <CheckupInfo>[
    CheckupInfo('ck_42d', 42, '42 天体检', '42-day checkup'),
    CheckupInfo('ck_3m', 91, '3 月龄体检', '3-month checkup'),
    CheckupInfo('ck_6m', 183, '6 月龄体检', '6-month checkup'),
    CheckupInfo('ck_8m', 244, '8 月龄体检', '8-month checkup'),
    CheckupInfo('ck_12m', 365, '12 月龄体检', '12-month checkup'),
    CheckupInfo('ck_18m', 548, '18 月龄体检', '18-month checkup'),
    CheckupInfo('ck_24m', 730, '24 月龄体检', '24-month checkup'),
  ];

  /// 根据出生日期返回尚未完成且即将到期的疫苗剂次
  static List<({VaccineInfo vaccine, VaccineDose dose, DateTime dueDate})>
      upcomingVaccines(
    DateTime birthDate,
    Set<String> completedDoseKeys,
  ) {
    final now = DateTime.now();
    final result =
        <({VaccineInfo vaccine, VaccineDose dose, DateTime dueDate})>[];
    for (final v in vaccines) {
      for (final d in v.doses) {
        final key = '${v.id}_${d.dose}';
        if (completedDoseKeys.contains(key)) continue;
        final due = DateTime(
          birthDate.year,
          birthDate.month + d.recommendedAgeMonths,
          birthDate.day,
        );
        if (due.isBefore(now.add(const Duration(days: 60)))) {
          result.add((vaccine: v, dose: d, dueDate: due));
        }
      }
    }
    result.sort((a, b) => a.dueDate.compareTo(b.dueDate));
    return result;
  }

  /// 即将到来的体检
  static List<CheckupInfo> upcomingCheckups(
    DateTime birthDate,
    Set<String> completedIds,
  ) {
    final now = DateTime.now();
    final result = <CheckupInfo>[];
    for (final c in checkups) {
      if (completedIds.contains(c.id)) continue;
      final due = birthDate.add(Duration(days: c.ageDays));
      if (due.isBefore(now.add(const Duration(days: 60)))) {
        result.add(c);
      }
    }
    return result;
  }
}
