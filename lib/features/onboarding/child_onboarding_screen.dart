import 'package:flutter/material.dart';

import '../../core/l10n/strings.dart';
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
    final s = S.of(context);
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const SizedBox(height: 32),
            Text(
              s.onboardTitle,
              style: t.textTheme.headlineMedium?.copyWith(height: 1.2),
            ),
            const SizedBox(height: 8),
            Text(
              s.onboardIntro,
              style: t.textTheme.bodyMedium?.copyWith(
                color: t.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 36),
            TextField(
              controller: _name,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                labelText: s.nickname,
                hintText: s.nicknameHint,
              ),
            ),
            const SizedBox(height: 20),
            Text(s.gender, style: t.textTheme.titleSmall),
            const SizedBox(height: 8),
            SegmentedButton<bool>(
              segments: [
                ButtonSegment(value: true, label: Text(s.boy)),
                ButtonSegment(value: false, label: Text(s.girl)),
              ],
              selected: {_male},
              onSelectionChanged: (v) => setState(() => _male = v.first),
            ),
            const SizedBox(height: 20),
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
            const SizedBox(height: 48),
            FilledButton(
              onPressed: _submit,
              child: Text(s.startRecording),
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
        SnackBar(content: Text(S.of(context).pleaseFillNickname)),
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
