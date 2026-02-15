/// 婴儿数据模型
class Baby {
  final String id;
  final String name;
  final DateTime birthDate;
  final bool isMale;

  const Baby({
    required this.id,
    required this.name,
    required this.birthDate,
    this.isMale = true,
  });
}
