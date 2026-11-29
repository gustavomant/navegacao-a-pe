import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:vibration/vibration.dart';

/// Distinct haptic patterns so the user can tell turns apart without
/// looking at the screen.
enum HapticCue { left, right, success, warning, tap }

/// Multimodal output: speech + vibration.
final feedbackProvider = Provider<FeedbackService>((ref) {
  final service = FeedbackService();
  ref.onDispose(service.dispose);
  return service;
});

class FeedbackService {
  FeedbackService() {
    unawaited(_init());
  }

  final FlutterTts _tts = FlutterTts();
  bool _ttsReady = false;

  Future<void> _init() async {
    try {
      await _tts.setLanguage('pt-BR');
      await _tts.setSpeechRate(0.52);
      await _tts.setPitch(1);
      await _tts.awaitSpeakCompletion(false);
      _ttsReady = true;
    } on Object {
      _ttsReady = false;
    }
  }

  Future<void> speak(String text) async {
    if (!_ttsReady) {
      await _init();
    }
    try {
      await _tts.stop();
      await _tts.speak(text);
    } on Object {
      // Speech is best effort in the prototype.
    }
  }

  Future<void> stopSpeaking() async {
    try {
      await _tts.stop();
    } on Object {
      // Ignore.
    }
  }

  Future<void> haptic(HapticCue cue) async {
    final hasVibrator = await Vibration.hasVibrator();
    if (!hasVibrator) {
      await HapticFeedback.mediumImpact();
      return;
    }
    // Left = two short pulses, right = one long pulse.
    final pattern = switch (cue) {
      HapticCue.left => const [0, 90, 110, 90],
      HapticCue.right => const [0, 380],
      HapticCue.success => const [0, 60, 80, 60, 80, 160],
      HapticCue.warning => const [0, 220, 140, 220, 140, 220],
      HapticCue.tap => const [0, 25],
    };
    await Vibration.vibrate(pattern: pattern);
  }

  void dispose() {
    unawaited(_tts.stop());
  }
}
