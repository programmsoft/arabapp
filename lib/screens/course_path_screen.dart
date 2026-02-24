import 'package:flutter/material.dart';

import '../models/learning_unit.dart';
import '../models/lesson.dart';
import '../state/app_state.dart';
import 'lesson_screen.dart';

class CoursePathScreen extends StatelessWidget {
  const CoursePathScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppState appState = AppStateScope.of(context);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: <Widget>[
        if (appState.hearts == 0)
          Card(
            color: const Color(0xFFFFF4E6),
            child: ListTile(
              leading: const Icon(Icons.warning_amber_rounded,
                  color: Color(0xFFD9480F)),
              title: const Text('Heart tugagan'),
              subtitle: const Text('Yangi dars uchun heart refill qiling.'),
              trailing: FilledButton(
                onPressed: appState.refillHearts,
                child: const Text('Refill'),
              ),
            ),
          ),
        for (int unitIndex = 0;
            unitIndex < appState.units.length;
            unitIndex++) ...<Widget>[
          _UnitHeader(
            unit: appState.units[unitIndex],
            completed: appState.completedLessonsInUnit(unitIndex),
            total: appState.units[unitIndex].lessons.length,
            unlocked: appState.isUnitUnlocked(unitIndex),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 14,
            children: List<Widget>.generate(
              appState.units[unitIndex].lessons.length,
              (int lessonIndex) {
                final Lesson lesson =
                    appState.units[unitIndex].lessons[lessonIndex];
                final bool unlocked =
                    appState.isLessonUnlocked(unitIndex, lessonIndex);
                final bool completed = appState.isLessonCompleted(lesson.id);
                final int bestScore = appState.bestScoreForLesson(lesson.id);
                return _LessonNode(
                  number: lessonIndex + 1,
                  title: lesson.title,
                  unlocked: unlocked,
                  completed: completed,
                  bestScore: bestScore,
                  onTap: unlocked
                      ? () {
                          if (appState.hearts == 0) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Heart tugagan. Iltimos refill qiling.',
                                ),
                              ),
                            );
                            return;
                          }
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => LessonScreen(
                                unitIndex: unitIndex,
                                lessonIndex: lessonIndex,
                                lesson: lesson,
                              ),
                            ),
                          );
                        }
                      : null,
                );
              },
            ),
          ),
          const SizedBox(height: 20),
        ],
      ],
    );
  }
}

class _UnitHeader extends StatelessWidget {
  const _UnitHeader({
    required this.unit,
    required this.completed,
    required this.total,
    required this.unlocked,
  });

  final LearningUnit unit;
  final int completed;
  final int total;
  final bool unlocked;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: unit.color.withValues(alpha: unlocked ? 0.12 : 0.07),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: unit.color.withValues(alpha: 0.32),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  unit.title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              if (!unlocked)
                const Icon(
                  Icons.lock_rounded,
                  size: 18,
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(unit.description),
          const SizedBox(height: 8),
          Text(
            '$completed/$total dars yakunlandi',
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

class _LessonNode extends StatelessWidget {
  const _LessonNode({
    required this.number,
    required this.title,
    required this.unlocked,
    required this.completed,
    required this.bestScore,
    this.onTap,
  });

  final int number;
  final String title;
  final bool unlocked;
  final bool completed;
  final int bestScore;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final Color color = completed
        ? const Color(0xFF2B8A3E)
        : unlocked
            ? const Color(0xFF1971C2)
            : const Color(0xFFADB5BD);
    final IconData icon = completed
        ? Icons.check_rounded
        : unlocked
            ? Icons.play_arrow_rounded
            : Icons.lock_outline_rounded;
    return SizedBox(
      width: 112,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Column(
          children: <Widget>[
            Container(
              height: 74,
              width: 74,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.15),
                shape: BoxShape.circle,
                border: Border.all(color: color, width: 2),
              ),
              child: Icon(icon, color: color, size: 30),
            ),
            const SizedBox(height: 6),
            Text(
              '$number-dars',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
            Text(
              title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
            ),
            if (bestScore > 0)
              Text(
                'Best: $bestScore%',
                style: const TextStyle(fontSize: 11),
              ),
          ],
        ),
      ),
    );
  }
}
