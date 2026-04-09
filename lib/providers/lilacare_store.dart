import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/models/child_profile.dart';
import '../data/models/diet_entry.dart';
import '../data/models/growth_point.dart';
import '../data/models/milestone_record.dart';
import '../data/models/vaccination_record.dart';

/// 业务数据按当前登录用户的 `userId` 分库存储在本地。
class LilaCareStore extends ChangeNotifier {
  LilaCareStore();

  String? _userId;
  ChildProfile? _child;
  final List<GrowthPoint> _growth = [];
  final List<DietEntry> _diet = [];
  final List<MilestoneRecord> _milestones = [];
  final List<VaccinationRecord> _vaccinations = [];

  bool get hasUser => _userId != null;
  ChildProfile? get child => _child;
  List<GrowthPoint> get growthPoints => List.unmodifiable(_growth);
  List<DietEntry> get dietEntries => List.unmodifiable(_diet);
  List<MilestoneRecord> get milestones => List.unmodifiable(_milestones);
  List<VaccinationRecord> get vaccinations => List.unmodifiable(_vaccinations);
  bool get hasChild => _child != null;

  String _childKey(String uid) => 'lila_child_$uid';
  String _growthKey(String uid) => 'lila_growth_$uid';
  String _dietKey(String uid) => 'lila_diet_$uid';
  String _msKey(String uid) => 'lila_milestones_$uid';
  String _vacKey(String uid) => 'lila_vaccinations_$uid';

  // ---- Milestone helpers ----

  MilestoneRecord? milestoneFor(String id) {
    for (final m in _milestones) {
      if (m.id == id) return m;
    }
    return null;
  }

  VaccinationRecord? vaccinationFor(String vaccineId, int dose) {
    for (final v in _vaccinations) {
      if (v.vaccineId == vaccineId && v.dose == dose) return v;
    }
    return null;
  }

  Set<String> get completedVaccineDoseKeys =>
      _vaccinations.map((v) => '${v.vaccineId}_${v.dose}').toSet();

  Set<String> get completedCheckupIds {
    // Checkup IDs stored as milestones with a 'ck_' prefix
    return _milestones.where((m) => m.id.startsWith('ck_')).map((m) => m.id).toSet();
  }

  // ---- Load / detach ----

  Future<void> loadForUser(String userId) async {
    _userId = userId;
    final p = await SharedPreferences.getInstance();
    await _migrateLegacyKeysIfNeeded(p, userId);

    _child = null;
    _growth.clear();
    _diet.clear();
    _milestones.clear();
    _vaccinations.clear();

    final c = p.getString(_childKey(userId));
    if (c != null) {
      _child = ChildProfile.fromJson(jsonDecode(c) as Map<String, dynamic>);
    }
    _loadList(p, _growthKey(userId), _growth, GrowthPoint.fromJson);
    _loadList(p, _dietKey(userId), _diet, DietEntry.fromJson);
    _loadList(p, _msKey(userId), _milestones, MilestoneRecord.fromJson);
    _loadList(p, _vacKey(userId), _vaccinations, VaccinationRecord.fromJson);

    notifyListeners();
  }

  void _loadList<T>(SharedPreferences p, String key, List<T> target,
      T Function(Map<String, dynamic>) fromJson) {
    final raw = p.getString(key);
    if (raw == null) return;
    final list = jsonDecode(raw) as List<dynamic>;
    target.addAll(list.map((e) => fromJson(e as Map<String, dynamic>)));
  }

  void detachUser() {
    _userId = null;
    _child = null;
    _growth.clear();
    _diet.clear();
    _milestones.clear();
    _vaccinations.clear();
    notifyListeners();
  }

  // ---- Legacy migration ----

  Future<void> _migrateLegacyKeysIfNeeded(SharedPreferences p, String userId) async {
    if (p.getString(_childKey(userId)) != null) return;
    final oldC = p.getString('lila_child');
    final oldG = p.getString('lila_growth');
    final oldD = p.getString('lila_diet');
    if (oldC == null && oldG == null && oldD == null) return;
    if (oldC != null) await p.setString(_childKey(userId), oldC);
    if (oldG != null) await p.setString(_growthKey(userId), oldG);
    if (oldD != null) await p.setString(_dietKey(userId), oldD);
    await p.remove('lila_child');
    await p.remove('lila_growth');
    await p.remove('lila_diet');
  }

  // ---- Child ----

  Future<void> setChild(ChildProfile profile) async {
    _ensureUser();
    _child = profile;
    notifyListeners();
    await _persist();
  }

  // ---- Growth ----

  Future<void> addGrowthPoint({
    required DateTime date,
    double? weightKg,
    double? heightCm,
    double? headCm,
  }) async {
    _ensureUser();
    _growth.add(GrowthPoint(
      id: '${DateTime.now().microsecondsSinceEpoch}_g',
      date: date,
      weightKg: weightKg,
      heightCm: heightCm,
      headCm: headCm,
    ));
    _growth.sort((a, b) => a.date.compareTo(b.date));
    notifyListeners();
    await _persist();
  }

  Future<void> removeGrowth(String id) async {
    _ensureUser();
    _growth.removeWhere((e) => e.id == id);
    notifyListeners();
    await _persist();
  }

  // ---- Diet ----

  Future<void> addDiet({
    required DietMealType type,
    DateTime? at,
    int? amountMl,
    String? note,
  }) async {
    _ensureUser();
    _diet.insert(
      0,
      DietEntry(
        id: '${DateTime.now().microsecondsSinceEpoch}_d',
        at: at ?? DateTime.now(),
        type: type,
        amountMl: amountMl,
        note: note,
      ),
    );
    notifyListeners();
    await _persist();
  }

  Future<void> removeDiet(String id) async {
    _ensureUser();
    _diet.removeWhere((e) => e.id == id);
    notifyListeners();
    await _persist();
  }

  // ---- Milestones ----

  Future<void> setMilestone(String id, DateTime date) async {
    _ensureUser();
    _milestones.removeWhere((m) => m.id == id);
    _milestones.add(MilestoneRecord(id: id, achievedDate: date));
    notifyListeners();
    await _persist();
  }

  Future<void> removeMilestone(String id) async {
    _ensureUser();
    _milestones.removeWhere((m) => m.id == id);
    notifyListeners();
    await _persist();
  }

  // ---- Vaccination ----

  Future<void> setVaccination(String vaccineId, int dose, DateTime date) async {
    _ensureUser();
    _vaccinations.removeWhere((v) => v.vaccineId == vaccineId && v.dose == dose);
    _vaccinations.add(VaccinationRecord(vaccineId: vaccineId, dose: dose, dateGiven: date));
    notifyListeners();
    await _persist();
  }

  Future<void> removeVaccination(String vaccineId, int dose) async {
    _ensureUser();
    _vaccinations.removeWhere((v) => v.vaccineId == vaccineId && v.dose == dose);
    notifyListeners();
    await _persist();
  }

  // ---- Clear ----

  Future<void> clearChild() async {
    _ensureUser();
    _child = null;
    _growth.clear();
    _diet.clear();
    _milestones.clear();
    _vaccinations.clear();
    notifyListeners();
    final uid = _userId!;
    final p = await SharedPreferences.getInstance();
    await p.remove(_childKey(uid));
    await p.remove(_growthKey(uid));
    await p.remove(_dietKey(uid));
    await p.remove(_msKey(uid));
    await p.remove(_vacKey(uid));
  }

  // ---- Persist ----

  void _ensureUser() {
    if (_userId == null) throw StateError('LilaCareStore: 未绑定用户，请先登录');
  }

  Future<void> _persist() async {
    final uid = _userId;
    if (uid == null) return;
    final p = await SharedPreferences.getInstance();
    if (_child != null) {
      await p.setString(_childKey(uid), jsonEncode(_child!.toJson()));
    } else {
      await p.remove(_childKey(uid));
    }
    await p.setString(_growthKey(uid), jsonEncode(_growth.map((e) => e.toJson()).toList()));
    await p.setString(_dietKey(uid), jsonEncode(_diet.map((e) => e.toJson()).toList()));
    await p.setString(_msKey(uid), jsonEncode(_milestones.map((e) => e.toJson()).toList()));
    await p.setString(_vacKey(uid), jsonEncode(_vaccinations.map((e) => e.toJson()).toList()));
  }
}
