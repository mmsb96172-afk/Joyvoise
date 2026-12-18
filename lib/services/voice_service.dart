import 'dart:async';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_recognition_error.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';
class VoiceService {
  final stt = SpeechToText();
  final tts = FlutterTts();
  bool ready = false;
  Future<void> init() async {
    ready = await stt.initialize(debugLogging: false);
    try { await tts.setLanguage('ar'); } catch (_) {}
    await tts.setSpeechRate(0.5);
  }
  Future<String> listenOnce({String locale = 'ar'}) async {
    final completer = Completer<String>();
    String last = '';
    void done([String? t]) { if (!completer.isCompleted) completer.complete(t ?? last); }
    await stt.listen(
      onResult: (SpeechRecognitionResult r) { last = r.recognizedWords; if (r.finalResult) done(last); },
      onStatus: (s) { if (s == 'done' || s == 'end' || s == 'notListening') done(); },
      onError: (SpeechRecognitionError e) => done(),
      localeId: locale,
    );
    final text = await completer.future.timeout(const Duration(seconds: 15), onTimeout: () => last);
    return text.trim();
  }
  Future<void> speak(String text) async { await tts.stop(); await tts.speak(text); }
}
