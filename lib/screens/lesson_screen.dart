import 'package:flutter/material.dart';

import '../models/challenge.dart';
import '../models/lesson.dart';
import '../services/arabic_tts_service.dart';
import '../state/app_state.dart';

class LessonScreen extends StatefulWidget {
  const LessonScreen({
    required this.unitIndex,
    required this.lessonIndex,
    required this.lesson,
    super.key,
  });

  final int unitIndex;
  final int lessonIndex;
  final Lesson lesson;

  @override
  State<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends State<LessonScreen> {
  final ArabicTtsService _ttsService = ArabicTtsService();
  int _challengeIndex = 0;
  int? _selectedIndex;
  bool _answered = false;
  bool _lastAnswerCorrect = false;
  bool _finished = false;
  bool _failed = false;
  int _correctAnswers = 0;
  int _earnedXp = 0;
  bool _contextPrepared = false;
  bool _isSpeaking = false;

  LessonChallenge get _currentChallenge =>
      widget.lesson.challenges[_challengeIndex];

  @override
  void initState() {
    super.initState();
    _primeTts();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_contextPrepared) {
      final AppState appState = AppStateScope.of(context);
      appState.setLastPlayedLesson(widget.lesson.id);
      _contextPrepared = true;
    }
  }

  @override
  void dispose() {
    _ttsService.stop();
    super.dispose();
  }

  Future<void> _primeTts() async {
    await _ttsService.ensureReady();
  }

  void _onOptionTap(int index) {
    if (_answered) {
      return;
    }
    setState(() {
      _selectedIndex = index;
    });
  }

  void _onCheck() {
    if (_selectedIndex == null || _answered) {
      return;
    }
    final AppState appState = AppStateScope.of(context);
    final bool correct = _selectedIndex == _currentChallenge.correctIndex;

    setState(() {
      _answered = true;
      _lastAnswerCorrect = correct;
      if (correct) {
        _correctAnswers += 1;
      } else {
        final bool stillAlive = appState.consumeHeart();
        if (!stillAlive) {
          _finished = true;
          _failed = true;
        }
      }
    });
  }

  void _onContinue() {
    if (_failed) {
      Navigator.of(context).pop();
      return;
    }
    final bool isLastChallenge =
        _challengeIndex == widget.lesson.challenges.length - 1;
    if (isLastChallenge) {
      final AppState appState = AppStateScope.of(context);
      final int beforeXp = appState.xp;
      appState.completeLesson(
        lesson: widget.lesson,
        correctAnswers: _correctAnswers,
      );
      setState(() {
        _earnedXp = appState.xp - beforeXp;
        _finished = true;
      });
      return;
    }
    setState(() {
      _challengeIndex += 1;
      _selectedIndex = null;
      _answered = false;
      _lastAnswerCorrect = false;
    });
  }

  Future<void> _speakArabic(String text) async {
    if (_isSpeaking) {
      return;
    }
    setState(() {
      _isSpeaking = true;
    });
    final bool started = await _ttsService.speak(text);
    if (!mounted) {
      return;
    }
    if (!started) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
              'Audio hozir ishlamadi. Qurilma TTS sozlamasini tekshiring.'),
        ),
      );
    }
    setState(() {
      _isSpeaking = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final AppState appState = AppStateScope.of(context);
    if (_finished) {
      return _buildResult(context, appState);
    }

    final LessonChallenge challenge = _currentChallenge;
    final int total = widget.lesson.challenges.length;
    final double progress = (_challengeIndex + 1) / total;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.lesson.title),
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: <Widget>[
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Row(
              children: <Widget>[
                const Icon(Icons.favorite_rounded,
                    color: Color(0xFFD6336C), size: 20),
                const SizedBox(width: 4),
                Text(
                  '${appState.hearts}/5',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
        ],
        
      ),
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 10,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
            const SizedBox(height: 14),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  '${_challengeIndex + 1}/$total savol',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: <Widget>[
                  Text(
                    challenge.question,
                    style: const TextStyle(
                        fontSize: 22, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE7F5FF),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            challenge.prompt,
                            textAlign: challenge.promptIsArabic
                                ? TextAlign.right
                                : TextAlign.left,
                            textDirection: challenge.promptIsArabic
                                ? TextDirection.rtl
                                : TextDirection.ltr,
                            style: TextStyle(
                              fontSize: challenge.promptIsArabic ? 30 : 20,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        if (challenge.promptIsArabic) ...<Widget>[
                          const SizedBox(width: 8),
                          IconButton.filledTonal(
                            onPressed: _isSpeaking
                                ? null
                                : () => _speakArabic(challenge.prompt),
                            icon: const Icon(Icons.volume_up_rounded),
                            tooltip: 'Talaffuzni tinglash',
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  for (int i = 0; i < challenge.options.length; i++)
                    _OptionTile(
                      option: challenge.options[i],
                      index: i,
                      selectedIndex: _selectedIndex,
                      correctIndex: challenge.correctIndex,
                      answered: _answered,
                      onTap: () => _onOptionTap(i),
                      onSpeak: challenge.options[i].isArabic
                          ? () => _speakArabic(challenge.options[i].text)
                          : null,
                      isSpeaking: _isSpeaking,
                    ),
                ],
              ),
            ),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(
                  top: BorderSide(color: Color(0xFFDEE2E6)),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  if (_answered)
                    Text(
                      _lastAnswerCorrect
                          ? 'To\'g\'ri! ${challenge.tip}'
                          : 'Noto\'g\'ri. ${challenge.tip}',
                      style: TextStyle(
                        color: _lastAnswerCorrect
                            ? const Color(0xFF2B8A3E)
                            : const Color(0xFFC92A2A),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  if (_answered) const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: _answered ? _onContinue : _onCheck,
                      child: Text(
                        _answered
                            ? (_failed
                                ? 'Yopish'
                                : (_challengeIndex == total - 1
                                    ? 'Yakunlash'
                                    : 'Davom etish'))
                            : 'Tekshirish',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResult(BuildContext context, AppState appState) {
    final int total = widget.lesson.challenges.length;
    final int percent = ((_correctAnswers / total) * 100).round();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dars yakuni'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color:
                    _failed ? const Color(0xFFFFF5F5) : const Color(0xFFEBFBEE),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: _failed
                      ? const Color(0xFFFF8787)
                      : const Color(0xFF8CE99A),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    _failed ? 'Heart tugadi' : 'Ajoyib!',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: _failed
                          ? const Color(0xFFC92A2A)
                          : const Color(0xFF2B8A3E),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _failed
                        ? 'Dars oxirigacha bora olmadingiz. Heart refill qilib qayta urining.'
                        : 'Dars muvaffaqiyatli yakunlandi.',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: ListTile(
                leading: const Icon(Icons.check_circle_outline_rounded),
                title: const Text('To\'g\'ri javoblar'),
                trailing: Text('$_correctAnswers / $total'),
              ),
            ),
            const SizedBox(height: 10),
            Card(
              child: ListTile(
                leading: const Icon(Icons.percent_rounded),
                title: const Text('Aniqlik'),
                trailing: Text('$percent%'),
              ),
            ),
            const SizedBox(height: 10),
            Card(
              child: ListTile(
                leading: const Icon(Icons.bolt_rounded),
                title: const Text('Olingan XP'),
                trailing: Text(_failed ? '0' : '+$_earnedXp'),
              ),
            ),
            const Spacer(),
            if (_failed)
              Row(
                children: <Widget>[
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Orqaga'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton(
                      onPressed: () {
                        appState.refillHearts();
                        Navigator.of(context).pop();
                      },
                      child: const Text('Refill + qaytish'),
                    ),
                  ),
                ],
              )
            else
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Kurs yo\'liga qaytish'),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.option,
    required this.index,
    required this.selectedIndex,
    required this.correctIndex,
    required this.answered,
    required this.onTap,
    required this.isSpeaking,
    this.onSpeak,
  });

  final ChallengeOption option;
  final int index;
  final int? selectedIndex;
  final int correctIndex;
  final bool answered;
  final VoidCallback onTap;
  final VoidCallback? onSpeak;
  final bool isSpeaking;

  @override
  Widget build(BuildContext context) {
    final bool isSelected = selectedIndex == index;
    final bool isCorrect = index == correctIndex;
    Color borderColor = const Color(0xFFCED4DA);
    Color bgColor = Colors.white;

    if (answered && isCorrect) {
      borderColor = const Color(0xFF2B8A3E);
      bgColor = const Color(0xFFEBFBEE);
    } else if (answered && isSelected && !isCorrect) {
      borderColor = const Color(0xFFC92A2A);
      bgColor = const Color(0xFFFFF5F5);
    } else if (isSelected) {
      borderColor = const Color(0xFF1971C2);
      bgColor = const Color(0xFFE7F5FF);
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        onTap: answered ? null : onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: borderColor, width: 1.4),
          ),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  option.text,
                  textDirection:
                      option.isArabic ? TextDirection.rtl : TextDirection.ltr,
                  textAlign: option.isArabic ? TextAlign.right : TextAlign.left,
                  style: TextStyle(
                    fontSize: option.isArabic ? 25 : 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (onSpeak != null) ...<Widget>[
                const SizedBox(width: 8),
                IconButton(
                  onPressed: isSpeaking ? null : onSpeak,
                  icon: const Icon(Icons.volume_up_rounded),
                  tooltip: 'Tinglash',
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
