import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// 成长里程碑 - 第一次微笑、翻身、爬行等
class MilestonesScreen extends StatelessWidget {
  const MilestonesScreen({super.key});

  static const _defaultMilestones = [
    _MilestoneData('第一次微笑', Icons.sentiment_satisfied, false),
    _MilestoneData('第一次翻身', Icons.flip, false),
    _MilestoneData('第一次坐立', Icons.accessibility_new, false),
    _MilestoneData('第一次爬行', Icons.directions_run, false),
    _MilestoneData('第一次站立', Icons.straighten, false),
    _MilestoneData('第一次走路', Icons.directions_walk, false),
    _MilestoneData('第一次说话', Icons.record_voice_over, false),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('成长里程碑'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showAddMilestoneDialog(context),
          ),
        ],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _defaultMilestones.length,
        itemBuilder: (context, index) {
          final data = _defaultMilestones[index];
          return _MilestoneTile(
            title: data.title,
            icon: data.icon,
            completed: data.completed,
            onTap: () {},
          );
        },
      ),
    );
  }

  void _showAddMilestoneDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('添加里程碑'),
        content: const Text('自定义里程碑功能即将开放'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('确定'),
          ),
        ],
      ),
    );
  }
}

class _MilestoneData {
  final String title;
  final IconData icon;
  final bool completed;

  const _MilestoneData(this.title, this.icon, this.completed);
}

class _MilestoneTile extends StatelessWidget {
  final String title;
  final IconData icon;
  final bool completed;
  final VoidCallback onTap;

  const _MilestoneTile({
    required this.title,
    required this.icon,
    required this.completed,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        onTap: onTap,
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: completed
                ? Colors.green.withOpacity(0.2)
                : colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            icon,
            color: completed ? Colors.green : colorScheme.onSurfaceVariant,
          ),
        ),
        title: Text(
          title,
          style: TextStyle(
            decoration: completed ? TextDecoration.lineThrough : null,
            color: completed ? Colors.grey : null,
          ),
        ),
        trailing: completed
            ? const Icon(Icons.check_circle, color: Colors.green)
            : Icon(Icons.radio_button_unchecked, color: Colors.grey[400]),
      ),
    );
  }
}
