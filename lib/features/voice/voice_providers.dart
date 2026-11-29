import 'dart:async';

import 'package:caminhar/core/l10n.dart';
import 'package:caminhar/core/router.dart';
import 'package:caminhar/features/bus/bus_providers.dart';
import 'package:caminhar/features/navigation/navigation_providers.dart';
import 'package:caminhar/features/profiles/profile_model.dart';
import 'package:caminhar/features/profiles/profiles_providers.dart';
import 'package:caminhar/features/scenarios/scenarios_data.dart';
import 'package:caminhar/features/scenarios/scenarios_providers.dart';
import 'package:caminhar/features/settings/settings_providers.dart';
import 'package:caminhar/features/voice/voice_command.dart';
import 'package:caminhar/shared/feedback/feedback_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:speech_to_text/speech_to_text.dart';

enum VoiceStatus { idle, listening, done }

@immutable
class VoiceState {
  const VoiceState({
    this.status = VoiceStatus.idle,
    this.level = 0,
    this.transcript = '',
    this.reply = '',
  });

  final VoiceStatus status;

  /// Normalized microphone level (0..1) for the waveform.
  final double level;
  final String transcript;
  final String reply;

  VoiceState copyWith({
    VoiceStatus? status,
    double? level,
    String? transcript,
    String? reply,
  }) {
    return VoiceState(
      status: status ?? this.status,
      level: level ?? this.level,
      transcript: transcript ?? this.transcript,
      reply: reply ?? this.reply,
    );
  }
}

final voiceProvider = NotifierProvider<VoiceNotifier, VoiceState>(
  VoiceNotifier.new,
);

class VoiceNotifier extends Notifier<VoiceState> {
  final SpeechToText _speech = SpeechToText();
  bool _available = false;
  Timer? _hideTimer;

  AppLocalizations get _l10n => lookupAppLocalizations(const Locale('pt'));

  @override
  VoiceState build() {
    ref.onDispose(() => _hideTimer?.cancel());
    return const VoiceState();
  }

  Future<void> toggleListening() async {
    if (state.status == VoiceStatus.listening) {
      await _speech.stop();
      return;
    }
    _hideTimer?.cancel();
    await ref.read(feedbackProvider).stopSpeaking();
    _available =
        _available ||
        await _speech.initialize(
          onStatus: _onStatus,
          onError: (_) => _finish(_l10n.voiceNotUnderstood),
        );
    if (!_available) {
      _finish(_l10n.voiceUnavailable);
      return;
    }
    state = const VoiceState(status: VoiceStatus.listening);
    unawaited(ref.read(feedbackProvider).haptic(HapticCue.tap));
    await _speech.listen(
      onResult: (result) {
        state = state.copyWith(transcript: result.recognizedWords);
        if (result.finalResult) {
          handleText(result.recognizedWords);
        }
      },
      onSoundLevelChange: (level) {
        state = state.copyWith(level: ((level + 2) / 12).clamp(0.0, 1.0));
      },
      listenOptions: SpeechListenOptions(
        localeId: 'pt_BR',
        listenFor: const Duration(seconds: 8),
        pauseFor: const Duration(seconds: 2),
        partialResults: true,
        listenMode: ListenMode.confirmation,
        cancelOnError: true,
      ),
    );
  }

  /// Typed fallback and final speech result share the same path.
  void handleText(String text) {
    state = state.copyWith(transcript: text);
    final command = VoiceCommand.parse(text);
    _finish(_run(command, text));
  }

  void dismiss() {
    _hideTimer?.cancel();
    state = const VoiceState();
  }

  void _onStatus(String status) {
    if (status == SpeechToText.doneStatus &&
        state.status == VoiceStatus.listening &&
        state.transcript.isEmpty) {
      _finish(_l10n.voiceNotUnderstood);
    }
  }

  void _finish(String reply) {
    state = state.copyWith(status: VoiceStatus.done, reply: reply, level: 0);
    unawaited(ref.read(feedbackProvider).speak(reply));
    _hideTimer?.cancel();
    _hideTimer = Timer(const Duration(seconds: 5), dismiss);
  }

  String _run(VoiceCommand command, String text) {
    final router = ref.read(routerProvider);
    final navigation = ref.read(navigationProvider.notifier);
    switch (command) {
      case VoiceCommand.goToPlace:
        final id = VoiceCommand.placeOf(text) ?? scenarios.first.id;
        ref.read(selectedScenarioProvider.notifier).selectId(id);
        router.go(tripRouteFor(scenarioById(id)));
        return _l10n.voiceReplyDestination(scenarioById(id).destination.name);
      case VoiceCommand.goToDestination:
        router.go(AppRoutes.routes);
        return _l10n.voiceReplyDestination(
          ref.read(selectedScenarioProvider).destination.name,
        );
      case VoiceCommand.safest:
        _choose(RouteProfileId.safeNight);
        router.go(AppRoutes.routes);
        return _l10n.voiceReplySafest;
      case VoiceCommand.accessible:
        _choose(RouteProfileId.accessible);
        router.go(AppRoutes.routes);
        return _l10n.voiceReplyAccessible;
      case VoiceCommand.fastest:
        _choose(RouteProfileId.fast);
        router.go(AppRoutes.routes);
        return _l10n.voiceReplyFastest;
      case VoiceCommand.start:
        router.go(AppRoutes.orientation);
        return _l10n.voiceReplyStart;
      case VoiceCommand.alternative:
        navigation.showAlternative();
        router.go(AppRoutes.routes);
        return _l10n.voiceReplyAlternative;
      case VoiceCommand.continueRoute:
        navigation.dismissAlert();
        return _l10n.voiceReplyContinue;
      case VoiceCommand.seat || VoiceCommand.bus
          when ref.read(selectedScenarioProvider).buses.isEmpty:
        return _l10n.walkOnlyDestination;
      case VoiceCommand.seat:
        ref.read(seatOverrideProvider.notifier).set(seat: true);
        router.go(AppRoutes.bus);
        return _l10n.voiceReplySeat;
      case VoiceCommand.bus:
        router.go(AppRoutes.bus);
        return _l10n.voiceReplyBus;
      case VoiceCommand.stop:
        navigation.stop();
        router.go(AppRoutes.home);
        return _l10n.voiceReplyStop;
      case VoiceCommand.toggleTheme:
        ref.read(themePreferenceProvider.notifier).toggle();
        return _l10n.voiceReplyTheme;
      case VoiceCommand.help:
        return _l10n.voiceReplyHelp;
      case VoiceCommand.unknown:
        return _l10n.voiceNotUnderstood;
    }
  }

  /// The selected route follows the profile ranking, so picking the profile
  /// is enough to highlight the matching route.
  void _choose(RouteProfileId profile) {
    ref.read(activeProfileProvider.notifier).select(profile);
  }
}
