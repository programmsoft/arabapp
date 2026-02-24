import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/learning_unit.dart';
import '../models/lesson.dart';

class AppState extends ChangeNotifier {
  AppState({required this.units}) {
    _load();
  }

  final List<LearningUnit> units;
  static const String _storageKey = 'arabic_duolingo_progress_v1';

  bool _isReady = false;
  int _xp = 0;
  int _hearts = 5;
  int _streak = 1;
  String? _lastPlayedLessonId;
  final Set<String> _completedLessonIds = <String>{};
  final Map<String, int> _bestScores = <String, int>{};

  bool get isReady => _isReady;
  int get xp => _xp;
  int get hearts => _hearts;
  int get streak => _streak;
  int get completedLessonsCount => _completedLessonIds.length;
  int get totalLessons => units.fold<int>(
        0,
        (int value, LearningUnit unit) => value + unit.lessons.length,
      );
  double get completionPercent =>
      totalLessons == 0 ? 0 : completedLessonsCount / totalLessons;

  bool isLessonCompleted(String lessonId) =>
      _completedLessonIds.contains(lessonId);

  int bestScoreForLesson(String lessonId) => _bestScores[lessonId] ?? 0;

  Lesson? get lastPlayedLesson {
    if (_lastPlayedLessonId == null) {
      return null;
    }
    for (final LearningUnit unit in units) {
      for (final Lesson lesson in unit.lessons) {
        if (lesson.id == _lastPlayedLessonId) {
          return lesson;
        }
      }
    }
    return null;
  }

  bool isUnitUnlocked(int unitIndex) {
    if (unitIndex == 0) {
      return true;
    }
    final LearningUnit previousUnit = units[unitIndex - 1];
    return previousUnit.lessons
        .every((Lesson lesson) => isLessonCompleted(lesson.id));
  }

  bool isLessonUnlocked(int unitIndex, int lessonIndex) {
    if (!isUnitUnlocked(unitIndex)) {
      return false;
    }
    if (lessonIndex == 0) {
      return true;
    }
    final Lesson previousLesson = units[unitIndex].lessons[lessonIndex - 1];
    return isLessonCompleted(previousLesson.id);
  }

  int completedLessonsInUnit(int unitIndex) {
    final LearningUnit unit = units[unitIndex];
    return unit.lessons
        .where((Lesson lesson) => isLessonCompleted(lesson.id))
        .length;
  }

  void setLastPlayedLesson(String lessonId) {
    _lastPlayedLessonId = lessonId;
    _persist();
  }

  bool consumeHeart() {
    if (_hearts == 0) {
      return false;
    }
    _hearts -= 1;
    notifyListeners();
    _persist();
    return _hearts > 0;
  }

  void refillHearts() {
    _hearts = 5;
    notifyListeners();
    _persist();
  }

  void completeLesson({
    required Lesson lesson,
    required int correctAnswers,
  }) {
    final int totalQuestions = lesson.challenges.length;
    final int scorePercent = totalQuestions == 0
        ? 0
        : ((correctAnswers / totalQuestions) * 100).round();
    final int previousBest = _bestScores[lesson.id] ?? 0;
    final bool improved = scorePercent > previousBest;
    if (improved) {
      _bestScores[lesson.id] = scorePercent;
    }

    int gainedXp = 0;
    final bool firstCompletion = _completedLessonIds.add(lesson.id);
    if (firstCompletion) {
      gainedXp += lesson.xpReward;
    }
    if (improved) {
      gainedXp += 5;
    }
    if (scorePercent == 100) {
      gainedXp += 5;
    }
    _xp += gainedXp;
    _streak += firstCompletion ? 1 : 0;
    _hearts = 5;
    _lastPlayedLessonId = lesson.id;

    notifyListeners();
    _persist();
  }

  void resetAllProgress() {
    _xp = 0;
    _hearts = 5;
    _streak = 1;
    _lastPlayedLessonId = null;
    _completedLessonIds.clear();
    _bestScores.clear();
    notifyListeners();
    _persist();
  }

  Future<void> _load() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? raw = prefs.getString(_storageKey);
    if (raw != null && raw.isNotEmpty) {
      final Map<String, dynamic> json = jsonDecode(raw) as Map<String, dynamic>;
      _xp = (json['xp'] as num?)?.toInt() ?? 0;
      _hearts = (json['hearts'] as num?)?.toInt() ?? 5;
      _streak = (json['streak'] as num?)?.toInt() ?? 1;
      _lastPlayedLessonId = json['lastPlayedLessonId'] as String?;

      final List<dynamic> completed =
          json['completedLessons'] as List<dynamic>? ?? <dynamic>[];
      _completedLessonIds
        ..clear()
        ..addAll(completed.map((dynamic e) => e.toString()));

      final Map<String, dynamic> bestScoresRaw =
          json['bestScores'] as Map<String, dynamic>? ?? <String, dynamic>{};
      _bestScores
        ..clear()
        ..addEntries(
          bestScoresRaw.entries.map(
            (MapEntry<String, dynamic> entry) =>
                MapEntry<String, int>(entry.key, (entry.value as num).toInt()),
          ),
        );
    }
    _isReady = true;
    notifyListeners();
  }

  Future<void> _persist() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final Map<String, dynamic> payload = <String, dynamic>{
      'xp': _xp,
      'hearts': _hearts,
      'streak': _streak,
      'lastPlayedLessonId': _lastPlayedLessonId,
      'completedLessons': _completedLessonIds.toList(),
      'bestScores': _bestScores,
    };
    await prefs.setString(_storageKey, jsonEncode(payload));
  }
}

class AppStateScope extends InheritedNotifier<AppState> {
  const AppStateScope({
    required super.child,
    required AppState appState,
    super.key,
  }) : super(notifier: appState);

  static AppState of(BuildContext context) {
    final AppStateScope? scope =
        context.dependOnInheritedWidgetOfExactType<AppStateScope>();
    assert(scope != null, 'AppStateScope topilmadi.');
    return scope!.notifier!;
  }
}
