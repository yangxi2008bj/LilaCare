import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/l10n/strings.dart';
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
    final s = S.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(s.babyProfile),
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
            decoration: InputDecoration(labelText: s.nickname),
          ),
          const SizedBox(height: 16),
          Text(s.gender, style: t.textTheme.titleSmall),
          SegmentedButton<bool>(
            segments: [
              ButtonSegment(value: true, label: Text(s.boy)),
              ButtonSegment(value: false, label: Text(s.girl)),
            ],
            selected: {_male},
            onSelectionChanged: (v) => setState(() => _male = v.first),
          ),
          const SizedBox(height: 16),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(s.birthDate),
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
            child: Text(s.save),
          ),
        ],
      ),
    );
  }
}
