import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../core/config/app_config.dart';
import '../models/child_profile.dart';
import '../models/diet_entry.dart';
import '../models/growth_point.dart';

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
}

class GrowthAnalysisApi {
  GrowthAnalysisApi({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  Future<GrowthAnalysisResult> analyze({
    required ChildProfile child,
    required List<GrowthPoint> growth,
    required List<DietEntry> recentDiet,
  }) async {
    final uri = Uri.parse('${AppConfig.apiBaseUrl}/api/v1/analyze-growth');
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
      'recent_diet': recentDiet.take(20).map((d) {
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
    };

    final res = await _client.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(body),
    );

    if (res.statusCode != 200) {
      throw Exception('分析服务不可用 (${res.statusCode})');
    }

    return GrowthAnalysisResult.fromJson(
      jsonDecode(res.body) as Map<String, dynamic>,
    );
  }
}
