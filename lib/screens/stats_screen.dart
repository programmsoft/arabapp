import 'package:flutter/material.dart';

import '../state/app_state.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppState appState = AppStateScope.of(context);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: _StatCard(
                title: 'XP',
                value: '${appState.xp}',
                icon: Icons.bolt_rounded,
                color: const Color(0xFF2B8A3E),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _StatCard(
                title: 'Streak',
                value: '${appState.streak}',
                icon: Icons.local_fire_department_rounded,
                color: const Color(0xFFFF922B),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        _StatCard(
          title: 'Kurs progress',
          value: '${(appState.completionPercent * 100).toStringAsFixed(0)}%',
          icon: Icons.school_rounded,
          color: const Color(0xFF1971C2),
        ),
        const SizedBox(height: 18),
        const Text(
          'Unit bo\'yicha holat',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 10),
        for (int i = 0; i < appState.units.length; i++) ...<Widget>[
          Card(
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor:
                    appState.units[i].color.withValues(alpha: 0.18),
                child: Text('${i + 1}'),
              ),
              title: Text(appState.units[i].title),
              subtitle: Text(appState.units[i].description),
              trailing: Text(
                '${appState.completedLessonsInUnit(i)}/${appState.units[i].lessons.length}',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
          const SizedBox(height: 8),
        ],
        const SizedBox(height: 10),
        FilledButton.tonalIcon(
          onPressed: appState.hearts == 5 ? null : appState.refillHearts,
          icon: const Icon(Icons.favorite_rounded),
          label: const Text('Heart refill (5)'),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: () => _showResetDialog(context, appState),
          icon: const Icon(Icons.restart_alt_rounded),
          label: const Text('Progressni reset qilish'),
        ),
      ],
    );
  }

  Future<void> _showResetDialog(BuildContext context, AppState appState) async {
    final bool? approved = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Progressni tozalash'),
          content: const Text('Barcha dars holati va XP noldan boshlanadi.'),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Bekor qilish'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Tasdiqlash'),
            ),
          ],
        );
      },
    );

    if (approved == true) {
      appState.resetAllProgress();
    }
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String title;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFDEE2E6)),
      ),
      child: Row(
        children: <Widget>[
          CircleAvatar(
            radius: 18,
            backgroundColor: color.withValues(alpha: 0.14),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(title, style: const TextStyle(fontSize: 12)),
                Text(
                  value,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 20,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
