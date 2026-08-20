import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/l10n/strings.dart';
import '../../data/api/api_exceptions.dart';
import '../../data/api/growth_analysis_api.dart';
import '../../providers/lilacare_store.dart';

class InsightsTab extends StatefulWidget {
  const InsightsTab({super.key});

  @override
  State<InsightsTab> createState() => _InsightsTabState();
}

class _InsightsTabState extends State<InsightsTab> {
  final _api = GrowthAnalysisApi();
  String? _error;
  bool _loading = false;

  Future<void> _run() async {
    final store = context.read<LilaCareStore>();
    if (!store.hasChild) return;

    HapticFeedback.mediumImpact();
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final r = await _api.analyze(
        child: store.child!,
        growth: store.growthPoints,
        recentDiet: store.dietEntries,
        milestones: store.milestones,
        vaccinations: store.vaccinations,
      );
      if (mounted) {
        HapticFeedback.selectionClick();
        // 持久化结果，切 Tab / 重启后可直接展示，无需重新请求
        await store.setAnalysis(r);
      }
    } on ApiException catch (e) {
      if (mounted) {
        HapticFeedback.heavyImpact();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message)),
        );
      }
    } catch (e) {
      if (mounted) {
        HapticFeedback.heavyImpact();
        setState(() => _error = e.toString());
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  String _formatTime(DateTime dt) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${dt.year}-${two(dt.month)}-${two(dt.day)} ${two(dt.hour)}:${two(dt.minute)}';
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final s = S.of(context);
    final store = context.watch<LilaCareStore>();
    final result = store.analysis;
    final analyzedAt = store.analysisAt;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          s.insightsTitle,
          style: t.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        Text(
          s.insightsIntro,
          style: t.textTheme.bodyMedium?.copyWith(color: t.colorScheme.onSurfaceVariant),
        ),
        const SizedBox(height: 24),
        FilledButton(
          onPressed: _loading ? null : _run,
          child: _loading
              ? Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator.adaptive(strokeWidth: 2),
                    ),
                    const SizedBox(width: 12),
                    Text(s.analyzing),
                  ],
                )
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(result != null ? Icons.refresh : Icons.auto_awesome),
                    const SizedBox(width: 8),
                    Text(result != null ? s.regenerateAnalysis : s.generateAnalysis),
                  ],
                ),
        ),
        if (_error != null) ...[
          const SizedBox(height: 16),
          Card(
            color: t.colorScheme.errorContainer.withValues(alpha: 0.35),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                _error!,
                style: TextStyle(color: t.colorScheme.onErrorContainer),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            s.backendHint,
            style: t.textTheme.bodySmall,
          ),
        ],
        if (result != null) ...[
          const SizedBox(height: 24),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.psychology, color: t.colorScheme.primary),
                      const SizedBox(width: 8),
                      Text(
                        result.source == 'openai' ? s.smartReading : s.basicReading,
                        style: t.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  if (analyzedAt != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      s.lastAnalyzedAt(_formatTime(analyzedAt)),
                      style: t.textTheme.labelSmall?.copyWith(color: t.colorScheme.outline),
                    ),
                  ],
                  const SizedBox(height: 12),
                  Text(result.summary, style: t.textTheme.bodyLarge),
                  if (result.suggestions.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Text(s.suggestions, style: t.textTheme.titleSmall),
                    const SizedBox(height: 8),
                    ...result.suggestions.map(
                      (item) => Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('• ', style: t.textTheme.bodyLarge),
                            Expanded(child: Text(item)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            result.disclaimer,
            style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.outline),
          ),
        ],
      ],
    );
  }
}
