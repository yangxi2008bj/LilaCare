import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/api/user_data_api.dart';
import '../data/api/growth_analysis_api.dart';
import '../data/models/child_profile.dart';
import '../data/models/diet_entry.dart';
import '../data/models/growth_point.dart';
import '../data/models/milestone_record.dart';
import '../data/models/vaccination_record.dart';

/// 业务数据以整份文档的形式持久化到后端（user_data/{userId}.json）。
///
/// 本地 SharedPreferences 仅作为离线缓存兜底：
/// - 读取时优先后端，后端不可用时回退本地缓存；
/// - 写入时先写后端，成功后同步刷新本地缓存（后端失败则仅更新缓存，待恢复后重试保存）。
class LilaCareStore extends ChangeNotifier {
  LilaCareStore({UserDataApi? api}) : _api = api ?? UserDataApi();

  final UserDataApi _api;

  String? _userId;
  ChildProfile? _child;
  final List<GrowthPoint> _growth = [];
  final List<DietEntry> _diet = [];
  final List<MilestoneRecord> _milestones = [];
  final List<VaccinationRecord> _vaccinations = [];

  /// 最近一次生长洞察分析结果（持久化，避免每次都请求大模型）
  GrowthAnalysisResult? _analysis;
  DateTime? _analysisAt;

  /// 最近一次保存是否因后端不可用而只落到了本地缓存
  bool _pendingSync = false;

  bool get hasUser => _userId != null;
  ChildProfile? get child => _child;
  List<GrowthPoint> get growthPoints => List.unmodifiable(_growth);
  List<DietEntry> get dietEntries => List.unmodifiable(_diet);
  List<MilestoneRecord> get milestones => List.unmodifiable(_milestones);
  List<VaccinationRecord> get vaccinations => List.unmodifiable(_vaccinations);
  bool get hasChild => _child != null;

  /// 上次生长洞察分析结果（可能为空）
  GrowthAnalysisResult? get analysis => _analysis;
  DateTime? get analysisAt => _analysisAt;

  /// 保存/更新生长洞察分析结果并持久化
  Future<void> setAnalysis(GrowthAnalysisResult result, {DateTime? at}) async {
    _ensureUser();
    _analysis = result;
    _analysisAt = at ?? DateTime.now();
    notifyListeners();
    await _persist();
  }

  /// 是否存在尚未同步到后端的本地改动
  bool get pendingSync => _pendingSync;

  String _cacheKey(String uid) => 'lila_data_$uid';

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
    _child = null;
    _growth.clear();
    _diet.clear();
    _milestones.clear();
    _vaccinations.clear();
    _analysis = null;
    _analysisAt = null;
    _pendingSync = false;

    Map<String, dynamic>? doc;
    try {
      // 优先从后端读取
      doc = await _api.fetch(userId);
      // 后端读取成功后刷新本地缓存
      await _writeCache(userId, doc);
    } catch (_) {
      // 后端不可用：回退本地缓存
      doc = await _readCache(userId);
    }

    if (doc != null && doc.isNotEmpty) _applyDoc(doc);
    notifyListeners();
  }

  void detachUser() {
    _userId = null;
    _child = null;
    _growth.clear();
    _diet.clear();
    _milestones.clear();
    _vaccinations.clear();
    _analysis = null;
    _analysisAt = null;
    _pendingSync = false;
    notifyListeners();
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

  Future<void> updateGrowthPoint({
    required String id,
    required DateTime date,
    double? weightKg,
    double? heightCm,
    double? headCm,
  }) async {
    _ensureUser();
    final i = _growth.indexWhere((e) => e.id == id);
    if (i < 0) return;
    _growth[i] = GrowthPoint(
      id: id,
      date: date,
      weightKg: weightKg,
      heightCm: heightCm,
      headCm: headCm,
    );
    _growth.sort((a, b) => a.date.compareTo(b.date));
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

  Future<void> updateDiet({
    required String id,
    required DietMealType type,
    required DateTime at,
    int? amountMl,
    String? note,
  }) async {
    _ensureUser();
    final i = _diet.indexWhere((e) => e.id == id);
    if (i < 0) return;
    _diet[i] = DietEntry(
      id: id,
      at: at,
      type: type,
      amountMl: amountMl,
      note: note,
    );
    _diet.sort((a, b) => b.at.compareTo(a.at));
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
    _analysis = null;
    _analysisAt = null;
    notifyListeners();
    await _persist();
  }

  /// 若上次保存因后端不可用只落到本地，可调用此方法尝试重新同步到后端
  Future<bool> retrySync() async {
    if (!_pendingSync || _userId == null) return true;
    await _persist();
    return !_pendingSync;
  }

  // ---- Serialization ----

  Map<String, dynamic> _toDoc() => {
        if (_child != null) 'child': _child!.toJson(),
        'growth': _growth.map((e) => e.toJson()).toList(),
        'diet': _diet.map((e) => e.toJson()).toList(),
        'milestones': _milestones.map((e) => e.toJson()).toList(),
        'vaccinations': _vaccinations.map((e) => e.toJson()).toList(),
        if (_analysis != null)
          'analysis': {
            ..._analysis!.toJson(),
            if (_analysisAt != null) 'at': _analysisAt!.toIso8601String(),
          },
      };

  void _applyDoc(Map<String, dynamic> doc) {
    final c = doc['child'];
    if (c is Map<String, dynamic>) {
      _child = ChildProfile.fromJson(c);
    }
    _applyList(doc['growth'], _growth, GrowthPoint.fromJson);
    _applyList(doc['diet'], _diet, DietEntry.fromJson);
    _applyList(doc['milestones'], _milestones, MilestoneRecord.fromJson);
    _applyList(doc['vaccinations'], _vaccinations, VaccinationRecord.fromJson);
    final a = doc['analysis'];
    if (a is Map<String, dynamic>) {
      _analysis = GrowthAnalysisResult.fromJson(a);
      _analysisAt = DateTime.tryParse(a['at'] as String? ?? '');
    }
  }

  void _applyList<T>(
      dynamic raw, List<T> target, T Function(Map<String, dynamic>) fromJson) {
    if (raw is! List) return;
    target.addAll(raw.map((e) => fromJson(e as Map<String, dynamic>)));
  }

  // ---- Persist ----

  void _ensureUser() {
    if (_userId == null) throw StateError('LilaCareStore: 未绑定用户，请先登录');
  }

  Future<void> _persist() async {
    final uid = _userId;
    if (uid == null) return;
    final doc = _toDoc();

    // 始终先写本地缓存，保证离线时数据不丢
    await _writeCache(uid, doc);

    // 再尝试写后端
    try {
      await _api.save(uid, doc);
      _pendingSync = false;
    } catch (_) {
      _pendingSync = true;
    }
  }

  // ---- Local cache ----

  Future<void> _writeCache(String uid, Map<String, dynamic> doc) async {
    final p = await SharedPreferences.getInstance();
    await p.setString(_cacheKey(uid), jsonEncode(doc));
  }

  Future<Map<String, dynamic>?> _readCache(String uid) async {
    final p = await SharedPreferences.getInstance();
    final raw = p.getString(_cacheKey(uid));
    return raw == null ? null : jsonDecode(raw) as Map<String, dynamic>;
  }
}
