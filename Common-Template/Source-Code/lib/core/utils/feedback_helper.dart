import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';

/// Sensory-friendly haptics, soft system clicks, and optional Text-to-Speech.
class FeedbackHelper {
  FeedbackHelper();

  final FlutterTts _tts = FlutterTts();
  bool _ttsReady = false;

  Future<void> _ensureTts() async {
    if (_ttsReady) return;
    try {
      await _tts.setLanguage('en-US');
      await _tts.setSpeechRate(0.45);
      await _tts.setPitch(1.05);
      _ttsReady = true;
    } catch (_) {
      // Gracefully ignore when TTS engine is unavailable on device
    }
  }

  Future<void> stepComplete({required bool soundEnabled}) async {
    HapticFeedback.lightImpact();
    if (soundEnabled) {
      await SystemSound.play(SystemSoundType.click);
    }
  }

  Future<void> transitionWarning({required bool soundEnabled}) async {
    HapticFeedback.mediumImpact();
    if (soundEnabled) {
      await SystemSound.play(SystemSoundType.alert);
    }
  }

  Future<void> celebrate({required bool soundEnabled}) async {
    HapticFeedback.mediumImpact();
    if (soundEnabled) {
      await SystemSound.play(SystemSoundType.click);
    }
  }

  Future<void> speak(String text, {required bool enabled}) async {
    if (!enabled) return;
    try {
      await _ensureTts();
      await _tts.stop();
      await _tts.speak(text);
    } catch (_) {
      // Ignore speech errors so UX is never interrupted
    }
  }

  Future<void> stopSpeaking() async {
    try {
      await _tts.stop();
    } catch (_) {}
  }
}
