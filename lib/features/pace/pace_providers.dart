import 'dart:async';
import 'dart:convert';

import 'package:caminhar/features/pace/pace_model.dart';
import 'package:caminhar/features/scenarios/trip_mode.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Walking pace learned from previous walks (saved on the device).
final personalPaceProvider =
    NotifierProvider<PersonalPaceNotifier, PersonalPace>(
      PersonalPaceNotifier.new,
    );

class PersonalPaceNotifier extends Notifier<PersonalPace> {
  static const _key = 'personal_pace';

  @override
  PersonalPace build() {
    unawaited(_load());
    return const PersonalPace();
  }

  void learn(double ratio) {
    state = state.learn(ratio);
    unawaited(_save());
  }

  void reset() {
    state = const PersonalPace();
    unawaited(_save());
  }

  Future<void> _load() async {
    final raw = (await SharedPreferences.getInstance()).getString(_key);
    if (raw != null) {
      state = PersonalPace.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    }
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(state.toJson()));
  }
}

/// Slope measurements collected while walking (kept locally, capped).
final slopeLogProvider = NotifierProvider<SlopeLogNotifier, List<SlopeSample>>(
  SlopeLogNotifier.new,
);

class SlopeLogNotifier extends Notifier<List<SlopeSample>> {
  static const _key = 'slope_log';
  static const _maxSamples = 500;

  @override
  List<SlopeSample> build() {
    unawaited(_load());
    return const [];
  }

  void clear() {
    state = const [];
    unawaited(_save());
  }

  void add(SlopeSample sample) {
    final next = [...state, sample];
    state = next.length > _maxSamples
        ? next.sublist(next.length - _maxSamples)
        : next;
    unawaited(_save());
  }

  Future<void> _load() async {
    final raw = (await SharedPreferences.getInstance()).getString(_key);
    if (raw != null) {
      state = [
        for (final item in jsonDecode(raw) as List<dynamic>)
          SlopeSample.fromJson(item as Map<String, dynamic>),
      ];
    }
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key,
      jsonEncode([for (final s in state) s.toJson()]),
    );
  }
}

/// Whether walking times use the learned pace (T2 toggle, this session).
final usePersonalPaceProvider = NotifierProvider<UsePersonalPaceNotifier, bool>(
  UsePersonalPaceNotifier.new,
);

class UsePersonalPaceNotifier extends Notifier<bool> {
  @override
  bool build() => true;

  void toggle() => state = !state;
}

/// Pace used to show times: the learned one, or the average when the user
/// asked to see the standard time. By bike, the bike speed (not learned).
final effectivePaceProvider = Provider<PersonalPace>((ref) {
  final mode = ref.watch(tripModeProvider);
  if (mode != TripMode.walk) {
    return PersonalPace(factor: mode.timeFactor);
  }
  return ref.watch(usePersonalPaceProvider)
      ? ref.watch(personalPaceProvider)
      : const PersonalPace();
});
