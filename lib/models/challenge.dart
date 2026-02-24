enum ChallengeType {
  translateToUzbek,
  chooseArabic,
}

class ChallengeOption {
  final String text;
  final bool isArabic;

  const ChallengeOption({
    required this.text,
    this.isArabic = false,
  });
}

class LessonChallenge {
  final String id;
  final ChallengeType type;
  final String question;
  final String prompt;
  final bool promptIsArabic;
  final List<ChallengeOption> options;
  final int correctIndex;
  final String tip;

  const LessonChallenge({
    required this.id,
    required this.type,
    required this.question,
    required this.prompt,
    required this.options,
    required this.correctIndex,
    required this.tip,
    this.promptIsArabic = false,
  });
}
