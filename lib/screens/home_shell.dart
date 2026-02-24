import 'package:flutter/material.dart';

import '../state/app_state.dart';
import 'course_path_screen.dart';
import 'dashboard_screen.dart';
import 'stats_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final AppState appState = AppStateScope.of(context);
    final List<Widget> pages = <Widget>[
      DashboardScreen(
        onOpenPath: () => setState(() => _currentIndex = 1),
      ),
      const CoursePathScreen(),
      const StatsScreen(),
    ];
    const List<String> titles = <String>[
      'Arab Tili Pro',
      'Kurs yo\'li',
      'Natija',
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(titles[_currentIndex]),
        actions: <Widget>[
          _StatChip(
            icon: Icons.local_fire_department_rounded,
            label: '${appState.streak}',
            color: const Color(0xFFFF922B),
          ),
          _StatChip(
            icon: Icons.bolt_rounded,
            label: '${appState.xp}',
            color: const Color(0xFF2B8A3E),
          ),
          _StatChip(
            icon: Icons.favorite_rounded,
            label: '${appState.hearts}/5',
            color: appState.hearts == 0
                ? const Color(0xFFE03131)
                : const Color(0xFFD6336C),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: IndexedStack(
        index: _currentIndex,
        children: pages,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        destinations: const <NavigationDestination>[
          NavigationDestination(
            icon: Icon(Icons.home_rounded),
            label: 'Bosh sahifa',
          ),
          NavigationDestination(
            icon: Icon(Icons.route_rounded),
            label: 'Darslar',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_rounded),
            label: 'Natija',
          ),
        ],
        onDestinationSelected: (int index) {
          setState(() {
            _currentIndex = index;
          });
        },
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  const _StatChip({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        children: <Widget>[
          Icon(icon, color: color, size: 16),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
