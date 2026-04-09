import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../data/models/child_profile.dart';
import '../../providers/lilacare_store.dart';

/// 编辑宝宝档案
class BabyInfoScreen extends StatefulWidget {
  const BabyInfoScreen({super.key});

  @override
  State<BabyInfoScreen> createState() => _BabyInfoScreenState();
}

class _BabyInfoScreenState extends State<BabyInfoScreen> {
  late TextEditingController _name;
  late DateTime _birth;
  late bool _male;

  @override
  void initState() {
    super.initState();
    final c = context.read<LilaCareStore>().child!;
    _name = TextEditingController(text: c.name);
    _birth = c.birthDate;
    _male = c.isMale;
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('宝宝档案'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          TextField(
            controller: _name,
            decoration: const InputDecoration(labelText: '昵称'),
          ),
          const SizedBox(height: 16),
          Text('性别', style: t.textTheme.titleSmall),
          SegmentedButton<bool>(
            segments: const [
              ButtonSegment(value: true, label: Text('男孩')),
              ButtonSegment(value: false, label: Text('女孩')),
            ],
            selected: {_male},
            onSelectionChanged: (s) => setState(() => _male = s.first),
          ),
          const SizedBox(height: 16),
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
          const SizedBox(height: 32),
          FilledButton(
            onPressed: () async {
              final name = _name.text.trim();
              if (name.isEmpty) return;
              final old = context.read<LilaCareStore>().child!;
              await context.read<LilaCareStore>().setChild(
                    ChildProfile(
                      id: old.id,
                      name: name,
                      birthDate: DateTime(_birth.year, _birth.month, _birth.day),
                      isMale: _male,
                    ),
                  );
              if (context.mounted) context.pop();
            },
            child: const Text('保存'),
          ),
        ],
      ),
    );
  }
}
