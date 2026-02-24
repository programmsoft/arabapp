import 'challenge.dart';

class Lesson {
  final String id;
  final String title;
  final String subtitle;
  final int xpReward;
  final List<LessonChallenge> challenges;

  const Lesson({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.xpReward,
    required this.challenges,
  });
}
