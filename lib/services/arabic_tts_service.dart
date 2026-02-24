import 'package:flutter_tts/flutter_tts.dart';

class ArabicTtsService {
  final FlutterTts _tts = FlutterTts();
  bool _ready = false;

  Future<bool> ensureReady() async {
    if (_ready) {
      return true;
    }
    try {
      await _tts.awaitSpeakCompletion(true);
      await _tts.setSpeechRate(0.42);
      await _tts.setPitch(1.0);
      await _tts.setVolume(1.0);
      await _tts.setLanguage('ar-SA');
      _ready = true;
      return true;
    } catch (_) {
      try {
        await _tts.setLanguage('ar');
        _ready = true;
        return true;
      } catch (_) {
        return false;
      }
    }
  }

  Future<bool> speak(String text) async {
    final bool ready = await ensureReady();
    if (!ready) {
      return false;
    }
    await _tts.stop();
    await _tts.speak(text);
    return true;
  }

  Future<void> stop() async {
    await _tts.stop();
  }
}
