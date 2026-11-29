import 'dart:async';
import 'dart:convert';

import 'package:caminhar/core/prefs.dart';
import 'package:caminhar/features/profiles/profile_model.dart';
import 'package:caminhar/features/profiles/profile_schedule.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Clock used by the prototype. The demo menu can freeze it at a given time.
final clockProvider = NotifierProvider<ClockNotifier, DateTime>(
  ClockNotifier.new,
);

class ClockNotifier extends Notifier<DateTime> {
  @override
  DateTime build() => DateTime.now();

  void set(DateTime time) => state = time;

  void setTime(int hour, int minute) {
    final now = DateTime.now();
    state = DateTime(now.year, now.month, now.day, hour, minute);
  }
}

/// Whether the time of day defines the active profile (user control over
/// automation, heuristic H3). Saved on the device.
final autoProfileProvider = NotifierProvider<AutoProfileNotifier, bool>(
  AutoProfileNotifier.new,
);

class AutoProfileNotifier extends Notifier<bool> {
  static const _key = 'auto_profile';

  @override
  bool build() => ref.read(sharedPreferencesProvider).getBool(_key) ?? true;

  void set({required bool enabled}) {
    state = enabled;
    unawaited(ref.read(sharedPreferencesProvider).setBool(_key, enabled));
  }
}

/// Profiles created by the user, saved on the device.
final customProfilesProvider =
    NotifierProvider<CustomProfilesNotifier, List<RouteProfile>>(
      CustomProfilesNotifier.new,
    );

class CustomProfilesNotifier extends Notifier<List<RouteProfile>> {
  static const _storageKey = 'custom_profiles';

  @override
  List<RouteProfile> build() {
    final prefs = ref.read(sharedPreferencesProvider);
    final raw = prefs.getString(_storageKey);
    if (raw == null) {
      return const [];
    }
    try {
      return [
        for (final item in jsonDecode(raw) as List<dynamic>)
          RouteProfile.fromJson(item as Map<String, dynamic>),
      ];
    } on FormatException {
      unawaited(prefs.remove(_storageKey));
      return const [];
    }
  }

  /// Name of the custom profile whose schedule collides with [schedule],
  /// ignoring [except] (the profile being edited). Null when free.
  String? conflictWith(ProfileSchedule schedule, {String? except}) {
    for (final profile in state) {
      if (profile.customId == except) {
        continue;
      }
      if (profile.schedules.any(schedule.overlaps)) {
        return profile.name;
      }
    }
    return null;
  }

  /// Adds or replaces [profile] (matched by [RouteProfile.customId]).
  void save(RouteProfile profile) {
    final index = state.indexWhere((p) => p.customId == profile.customId);
    if (index < 0) {
      state = [...state, profile];
    } else {
      state = [...state]..[index] = profile;
    }
    unawaited(_persist());
  }

  void remove(String customId) {
    state = state.where((p) => p.customId != customId).toList();
    unawaited(_persist());
  }

  Future<void> _persist() async {
    await ref
        .read(sharedPreferencesProvider)
        .setString(
          _storageKey,
          jsonEncode([for (final p in state) p.toJson()]),
        );
  }
}

/// Profile defined by the time of day and the start of that period: a custom
/// profile whose schedule covers now wins; otherwise the default for the
/// time (night = Noturno Seguro). Custom × default overlap is allowed (custom
/// wins); custom × custom is not.
final scheduledPeriodProvider = Provider<(RouteProfile, DateTime)>((ref) {
  final now = ref.watch(clockProvider);
  for (final profile in ref.watch(customProfilesProvider)) {
    for (final schedule in profile.schedules) {
      if (schedule.startOf(now) case final start?) {
        return (profile, start);
      }
    }
  }
  return (
    RouteProfile.presets[RouteProfile.forTime(now)]!,
    RouteProfile.periodStart(now),
  );
});

final scheduledProfileProvider = Provider<RouteProfile>(
  (ref) => ref.watch(scheduledPeriodProvider).$1,
);

/// Profile the user picked by hand while automation is on. It holds until the
/// period it was picked in ends (e.g. tonight), even if the app restarts.
@immutable
class ManualOverride {
  const ManualOverride({required this.key, required this.period});

  final String key;
  final DateTime period;
}

final manualOverrideProvider =
    NotifierProvider<ManualOverrideNotifier, ManualOverride?>(
      ManualOverrideNotifier.new,
    );

class ManualOverrideNotifier extends Notifier<ManualOverride?> {
  static const _key = 'manual_override';

  @override
  ManualOverride? build() {
    final raw = ref.read(sharedPreferencesProvider).getString(_key);
    if (raw == null) {
      return null;
    }
    final json = jsonDecode(raw) as Map<String, dynamic>;
    return ManualOverride(
      key: json['key'] as String,
      period: DateTime.parse(json['period'] as String),
    );
  }

  void set(String key, DateTime period) {
    state = ManualOverride(key: key, period: period);
    unawaited(
      ref
          .read(sharedPreferencesProvider)
          .setString(
            _key,
            jsonEncode({'key': key, 'period': period.toIso8601String()}),
          ),
    );
  }

  void clear() {
    state = null;
    unawaited(ref.read(sharedPreferencesProvider).remove(_key));
  }
}

/// Active profile.
final activeProfileProvider =
    NotifierProvider<ActiveProfileNotifier, RouteProfile>(
      ActiveProfileNotifier.new,
    );

class ActiveProfileNotifier extends Notifier<RouteProfile> {
  /// With automation on: the custom profile scheduled for now, else the
  /// default for the time of day, unless the user picked another one in this
  /// same period. With automation off: the last profile the
  /// user picked (no automatic choice at all).
  @override
  RouteProfile build() {
    final auto = ref.watch(autoProfileProvider);
    if (!auto) {
      final key = ref.watch(lastChosenKeyProvider);
      final options = ref.watch(profileOptionsProvider);
      return options.where((p) => p.key == key).firstOrNull ??
          RouteProfile.presets[RouteProfileId.balanced]!;
    }
    final (scheduled, period) = ref.watch(scheduledPeriodProvider);
    final manual = ref.watch(manualOverrideProvider);
    if (manual != null && manual.period == period) {
      final options = ref.watch(profileOptionsProvider);
      final picked = options.where((p) => p.key == manual.key).firstOrNull;
      if (picked != null) {
        return picked;
      }
    }
    return scheduled;
  }

  void select(RouteProfileId id) => choose(RouteProfile.presets[id]!);

  /// Manual pick. It is also remembered as the last used profile, which is
  /// what stays active when automation is off.
  void choose(RouteProfile profile) {
    state = profile;
    ref.read(lastChosenKeyProvider.notifier).set(profile.key);
    if (ref.read(autoProfileProvider)) {
      final (scheduled, period) = ref.read(scheduledPeriodProvider);
      final manual = ref.read(manualOverrideProvider.notifier);
      if (profile.key == scheduled.key) {
        manual.clear();
      } else {
        manual.set(profile.key, period);
      }
    }
  }

  /// Changes a custom profile and saves it. Default profiles are permanent
  /// data, so changes to them are ignored.
  void update(RouteProfile profile) {
    if (!profile.isCustom) {
      return;
    }
    state = profile;
    ref.read(customProfilesProvider.notifier).save(profile);
  }
}

/// Every profile the user can pick: defaults first, then custom ones.
final profileOptionsProvider = Provider<List<RouteProfile>>(
  (ref) => [
    for (final id in RouteProfileId.presets) RouteProfile.presets[id]!,
    ...ref.watch(customProfilesProvider),
  ],
);

/// Key of the last profile the user picked, saved on the device. Used when
/// automation is off.
final lastChosenKeyProvider = NotifierProvider<LastChosenKeyNotifier, String?>(
  LastChosenKeyNotifier.new,
);

class LastChosenKeyNotifier extends Notifier<String?> {
  static const _key = 'last_profile';

  @override
  String? build() => ref.read(sharedPreferencesProvider).getString(_key);

  void set(String key) {
    if (key == state) {
      return;
    }
    state = key;
    unawaited(ref.read(sharedPreferencesProvider).setString(_key, key));
  }
}

/// [options] with the profile [firstKey] moved to the front. Lists apply it
/// once, when the screen opens, so cards do not jump while the user taps.
List<RouteProfile> selectedFirst(List<RouteProfile> options, String firstKey) =>
    [
      ...options.where((p) => p.key == firstKey),
      ...options.where((p) => p.key != firstKey),
    ];
