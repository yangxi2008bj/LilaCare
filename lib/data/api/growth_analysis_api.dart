import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../../core/config/app_config.dart';
import '../../core/who/vaccination_schedule.dart';
import '../models/child_profile.dart';
import '../models/diet_entry.dart';
import '../models/growth_point.dart';
import '../models/milestone_record.dart';
import '../models/vaccination_record.dart';
import 'api_exceptions.dart';

/// 发育里程碑预置 id → 中文名称（与 milestones_screen 的预置保持一致）。
/// 自定义里程碑的 id 本身即为名称，直接透传。
const _milestonePresetNames = <String, String>{
  'first_smile': '第一次微笑',
  'first_roll': '第一次翻身',
  'first_sit': '第一次坐立',
  'first_crawl': '第一次爬行',
  'first_stand': '第一次站立',
  'first_walk': '第一次走路',
  'first_word': '第一次说话',
};

class GrowthAnalysisResult {
  final String summary;
  final List<String> suggestions;
  final String disclaimer;
  final String source;

  GrowthAnalysisResult({
    required this.summary,
    required this.suggestions,
    required this.disclaimer,
    required this.source,
  });

  factory GrowthAnalysisResult.fromJson(Map<String, dynamic> j) {
    return GrowthAnalysisResult(
      summary: j['summary'] as String,
      suggestions:
          (j['suggestions'] as List<dynamic>).map((e) => e.toString()).toList(),
      disclaimer: j['disclaimer'] as String? ?? '',
      source: j['source'] as String? ?? 'heuristic',
    );
  }

  Map<String, dynamic> toJson() => {
        'summary': summary,
        'suggestions': suggestions,
        'disclaimer': disclaimer,
        'source': source,
      };
}

class GrowthAnalysisApi {
  GrowthAnalysisApi({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  static String _milestoneName(String id) => _milestonePresetNames[id] ?? id;

  static String _checkupName(String id) {
    for (final c in NipSchedule.checkups) {
      if (c.id == id) return c.nameZh;
    }
    return id;
  }

  static String _vaccineName(String vaccineId) {
    for (final v in NipSchedule.vaccines) {
      if (v.id == vaccineId) return v.nameZh;
    }
    return vaccineId;
  }

  Future<GrowthAnalysisResult> analyze({
    required ChildProfile child,
    required List<GrowthPoint> growth,
    required List<DietEntry> recentDiet,
    List<MilestoneRecord> milestones = const [],
    List<VaccinationRecord> vaccinations = const [],
  }) async {
    final uri = Uri.parse('${AppConfig.apiBaseUrl}/api/v1/analyze-growth');

    // 里程碑记录中 ck_ 前缀的是儿保体检，分流到 checkups；其余为发育里程碑
    final devMilestones = milestones.where((m) => !m.id.startsWith('ck_'));
    final checkupRecords = milestones.where((m) => m.id.startsWith('ck_'));

    final body = {
      'child_name': child.name,
      'sex': child.isMale ? 'male' : 'female',
      'birth_date': child.birthDate.toIso8601String().split('T').first,
      'growth_points': growth
          .map(
            (e) => {
              'date': e.date.toIso8601String().split('T').first,
              'weight_kg': e.weightKg,
              'height_cm': e.heightCm,
              'head_cm': e.headCm,
            },
          )
          .toList(),
      'recent_diet': recentDiet.take(40).map((d) {
        String? note = d.note;
        if (d.amountMl != null) {
          note = '${d.amountMl} ml${note != null && note.isNotEmpty ? '，$note' : ''}';
        }
        return {
          'date': d.at.toIso8601String().split('T').first,
          'meal_type': d.type.label,
          'note': note,
        };
      }).toList(),
      'milestones': devMilestones
          .map(
            (m) => {
              'name': _milestoneName(m.id),
              'achieved_date':
                  m.achievedDate.toIso8601String().split('T').first,
            },
          )
          .toList(),
      'vaccinations': vaccinations
          .map(
            (v) => {
              'name': _vaccineName(v.vaccineId),
              'dose': v.dose,
              'date_given': v.dateGiven.toIso8601String().split('T').first,
            },
          )
          .toList(),
      'checkups': checkupRecords
          .map(
            (c) => {
              'name': _checkupName(c.id),
              'date_done': c.achievedDate.toIso8601String().split('T').first,
            },
          )
          .toList(),
    };

    try {
      final res = await _client.post(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      ).timeout(const Duration(seconds: 60));

      if (res.statusCode != 200) {
        throw ServerException('分析服务返回了错误: ${res.body}', statusCode: res.statusCode);
      }

      return GrowthAnalysisResult.fromJson(
        jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>,
      );
    } on SocketException {
      throw NetworkException('网络连接失败，请检查您的网络设置');
    } on TimeoutException {
      throw TimeoutException('请求超时，请稍后重试');
    } catch (e) {
      // 重新抛出已知的 ApiException，或将未知错误包装
      if (e is ApiException) rethrow;
      throw ApiException('调用分析服务时发生未知错误: $e');
    }
  }
}
