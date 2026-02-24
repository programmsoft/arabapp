import 'package:flutter/material.dart';

import '../models/lesson.dart';
import '../state/app_state.dart';
import 'lesson_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    required this.onOpenPath,
    super.key,
  });

  final VoidCallback onOpenPath;

  @override
  Widget build(BuildContext context) {
    final AppState appState = AppStateScope.of(context);
    final _NextLesson? nextLesson = _findNextLesson(appState);
    final double progress = appState.completionPercent;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: <Widget>[
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: <Color>[Color(0xFF0B6D5D), Color(0xFF168772)],
            ),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const Text(
                'Kunlik maqsad',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '${(progress * 100).toStringAsFixed(0)}% kurs yakunlandi',
                style: const TextStyle(color: Colors.white),
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  minHeight: 10,
                  value: progress,
                  backgroundColor: Colors.white24,
                  valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: <Widget>[
                  const Icon(Icons.auto_awesome_rounded, color: Colors.white),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      nextLesson == null
                          ? 'Barcha darslar yakunlandi. Endi qayta mashq qiling.'
                          : 'Navbatdagi dars: ${nextLesson.lesson.title}',
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (nextLesson != null)
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
            ),
            onPressed: () {
              if (appState.hearts == 0) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content:
                        Text('Heart tugagan. Davom etish uchun refill qiling.'),
                  ),
                );
                return;
              }
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => LessonScreen(
                    unitIndex: nextLesson.unitIndex,
                    lessonIndex: nextLesson.lessonIndex,
                    lesson: nextLesson.lesson,
                  ),
                ),
              );
            },
            icon: const Icon(Icons.play_arrow_rounded),
            label: const Text('Davom etish'),
          )
        else
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
            ),
            onPressed: onOpenPath,
            icon: const Icon(Icons.route_rounded),
            label: const Text('Kurs yo\'liga o\'tish'),
          ),
        const SizedBox(height: 16),
        const Card(
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Tezkor kartochkalar',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                ),
                SizedBox(height: 12),
                _WordTile(
                    arabic: 'مَرْحَبًا',
                    translit: 'Marhaban',
                    meaning: 'Salom'),
                Divider(height: 18),
                _WordTile(
                    arabic: 'شُكْرًا', translit: 'Shukran', meaning: 'Rahmat'),
                Divider(height: 18),
                _WordTile(
                    arabic: 'مَا اسْمُكَ؟',
                    translit: 'Ma ismuka?',
                    meaning: 'Ismingiz nima?'),
                Divider(height: 18),
                _WordTile(
                    arabic: 'كَيْفَ حَالُكَ؟',
                    translit: 'Kayfa haluk?',
                    meaning: 'Qalaysiz?'),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        FilledButton.tonalIcon(
          onPressed: onOpenPath,
          icon: const Icon(Icons.school_rounded),
          label: const Text('Barcha darslarni ko\'rish'),
        ),
      ],
    );
  }

  _NextLesson? _findNextLesson(AppState appState) {
    for (int unitIndex = 0; unitIndex < appState.units.length; unitIndex++) {
      for (int lessonIndex = 0;
          lessonIndex < appState.units[unitIndex].lessons.length;
          lessonIndex++) {
        final Lesson lesson = appState.units[unitIndex].lessons[lessonIndex];
        final bool unlocked = appState.isLessonUnlocked(unitIndex, lessonIndex);
        if (unlocked && !appState.isLessonCompleted(lesson.id)) {
          return _NextLesson(
            unitIndex: unitIndex,
            lessonIndex: lessonIndex,
            lesson: lesson,
          );
        }
      }
    }
    return null;
  }
}

class _WordTile extends StatelessWidget {
  const _WordTile({
    required this.arabic,
    required this.translit,
    required this.meaning,
  });

  final String arabic;
  final String translit;
  final String meaning;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
          child: Text(
            arabic,
            textAlign: TextAlign.right,
            textDirection: TextDirection.rtl,
            style: const TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            '$translit\n$meaning',
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}

class _NextLesson {
  const _NextLesson({
    required this.unitIndex,
    required this.lessonIndex,
    required this.lesson,
  });

  final int unitIndex;
  final int lessonIndex;
  final Lesson lesson;
}
