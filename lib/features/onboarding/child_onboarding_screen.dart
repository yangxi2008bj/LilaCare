import 'package:flutter/material.dart';

import '../../data/models/child_profile.dart';

class ChildOnboardingScreen extends StatefulWidget {
  const ChildOnboardingScreen({super.key, required this.onSubmit});

  final ValueChanged<ChildProfile> onSubmit;

  @override
  State<ChildOnboardingScreen> createState() => _ChildOnboardingScreenState();
}

class _ChildOnboardingScreenState extends State<ChildOnboardingScreen> {
  final _name = TextEditingController();
  DateTime _birth = DateTime.now().subtract(const Duration(days: 180));
  bool _male = true;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const SizedBox(height: 32),
            Text(
              '先认识一下\n小宝宝吧',
              style: t.textTheme.headlineMedium?.copyWith(height: 1.2),
            ),
            const SizedBox(height: 8),
            Text(
              '用于计算月龄、生长曲线与饮食记录上下文。信息仅存于本机。',
              style: t.textTheme.bodyMedium?.copyWith(
                color: t.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 36),
            TextField(
              controller: _name,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: '昵称',
                hintText: '例如：果果',
              ),
            ),
            const SizedBox(height: 20),
            Text('性别', style: t.textTheme.titleSmall),
            const SizedBox(height: 8),
            SegmentedButton<bool>(
              segments: const [
                ButtonSegment(value: true, label: Text('男孩')),
                ButtonSegment(value: false, label: Text('女孩')),
              ],
              selected: {_male},
              onSelectionChanged: (s) => setState(() => _male = s.first),
            ),
            const SizedBox(height: 20),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('出生日期'),
              subtitle: Text(
                '${_birth.year}-${_birth.month.toString().padLeft(2, '0')}-${_birth.day.toString().padLeft(2, '0')}',
              ),
              trailing: const Icon(Icons.calendar_month),
              onTap: () async {
                final d = await showDatePicker(
                  context: context,
                  initialDate: _birth,
                  firstDate: DateTime.now().subtract(const Duration(days: 800)),
                  lastDate: DateTime.now(),
                );
                if (d != null) setState(() => _birth = d);
              },
            ),
            const SizedBox(height: 48),
            FilledButton(
              onPressed: _submit,
              child: const Text('开始记录'),
            ),
          ],
        ),
      ),
    );
  }

  void _submit() {
    final name = _name.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('请填写宝宝昵称')),
      );
      return;
    }
    widget.onSubmit(
      ChildProfile(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: name,
        birthDate: DateTime(_birth.year, _birth.month, _birth.day),
        isMale: _male,
      ),
    );
  }
}
