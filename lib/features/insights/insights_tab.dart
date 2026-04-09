import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/api/growth_analysis_api.dart';
import '../../providers/lilacare_store.dart';

class InsightsTab extends StatefulWidget {
  const InsightsTab({super.key});

  @override
  State<InsightsTab> createState() => _InsightsTabState();
}

class _InsightsTabState extends State<InsightsTab> {
  final _api = GrowthAnalysisApi();
  GrowthAnalysisResult? _result;
  String? _error;
  bool _loading = false;

  Future<void> _run() async {
    final store = context.read<LilaCareStore>();
    if (!store.hasChild) return;

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final r = await _api.analyze(
        child: store.child!,
        growth: store.growthPoints,
        recentDiet: store.dietEntries,
      );
      if (mounted) setState(() => _result = r);
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _result = null;
        });
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          '成长洞察',
          style: t.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        Text(
          '结合生长测量与饮食记录，由服务端生成解读（可接入大模型）。',
          style: t.textTheme.bodyMedium?.copyWith(color: t.colorScheme.onSurfaceVariant),
        ),
        const SizedBox(height: 24),
        FilledButton(
          onPressed: _loading ? null : _run,
          child: _loading
              ? const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                    SizedBox(width: 12),
                    Text('分析中…'),
                  ],
                )
              : const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.auto_awesome),
                    SizedBox(width: 8),
                    Text('生成分析'),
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
            '请确认已启动后端（见项目 backend/README），\n'
            '模拟器默认连接 10.0.2.2:8000。',
            style: t.textTheme.bodySmall,
          ),
        ],
        if (_result != null) ...[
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
                        _result!.source == 'openai' ? '智能解读' : '基础解读',
                        style: t.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(_result!.summary, style: t.textTheme.bodyLarge),
                  if (_result!.suggestions.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Text('建议', style: t.textTheme.titleSmall),
                    const SizedBox(height: 8),
                    ..._result!.suggestions.map(
                      (s) => Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('• ', style: t.textTheme.bodyLarge),
                            Expanded(child: Text(s)),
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
            _result!.disclaimer,
            style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.outline),
          ),
        ],
      ],
    );
  }
}
