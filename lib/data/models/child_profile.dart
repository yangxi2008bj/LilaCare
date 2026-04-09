class ChildProfile {
  final String id;
  final String name;
  final DateTime birthDate;
  final bool isMale;

  const ChildProfile({
    required this.id,
    required this.name,
    required this.birthDate,
    required this.isMale,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'birthDate': birthDate.toIso8601String(),
        'isMale': isMale,
      };

  factory ChildProfile.fromJson(Map<String, dynamic> j) {
    return ChildProfile(
      id: j['id'] as String,
      name: j['name'] as String,
      birthDate: DateTime.parse(j['birthDate'] as String),
      isMale: j['isMale'] as bool,
    );
  }
}
