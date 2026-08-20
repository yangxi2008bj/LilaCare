import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/l10n/strings.dart';
import '../../providers/lilacare_store.dart';
import '../dashboard/dashboard_tab.dart';
import '../diet/diet_tab.dart';
import '../growth/growth_tab.dart';
import '../insights/insights_tab.dart';
import '../more/more_tab.dart';
import '../onboarding/child_onboarding_screen.dart';

class MainShellScreen extends StatefulWidget {
  const MainShellScreen({super.key});

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  int _index = 0;

  void _goDiet() => setState(() => _index = 1);
  void _goGrowth() => setState(() => _index = 2);

  void _onSelect(int i) {
    if (i == _index) return;
    // HIG：切换主要视图给予轻量触觉确认。
    HapticFeedback.selectionClick();
    setState(() => _index = i);
  }

  @override
  Widget build(BuildContext context) {
    final hasChild = context.select((LilaCareStore s) => s.hasChild);
    final s = S.of(context);

    if (!hasChild) {
      return ChildOnboardingScreen(
        onSubmit: (p) => context.read<LilaCareStore>().setChild(p),
      );
    }

    final pages = [
      DashboardTab(onAddDiet: _goDiet, onAddGrowth: _goGrowth),
      const DietTab(),
      const GrowthTab(),
      const InsightsTab(),
      const MoreTab(),
    ];

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: IndexedStack(index: _index, children: pages),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _onSelect,
        destinations: [
          NavigationDestination(icon: const Icon(Icons.home_outlined), selectedIcon: const Icon(Icons.home), label: s.home),
          NavigationDestination(icon: const Icon(Icons.restaurant_outlined), selectedIcon: const Icon(Icons.restaurant), label: s.diet),
          NavigationDestination(icon: const Icon(Icons.show_chart_outlined), selectedIcon: const Icon(Icons.show_chart), label: s.growth),
          NavigationDestination(icon: const Icon(Icons.lightbulb_outline), selectedIcon: const Icon(Icons.lightbulb), label: s.insights),
          NavigationDestination(icon: const Icon(Icons.menu), selectedIcon: const Icon(Icons.menu_open), label: s.more),
        ],
      ),
    );
  }
}
