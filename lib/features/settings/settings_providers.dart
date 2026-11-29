import 'dart:async';
import 'dart:ui';

import 'package:caminhar/core/prefs.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// App theme, a system option independent of the time of day and of the
/// walking profile (the night profile is about the route, not the colors).
enum ThemePreference {
  system,
  light,
  dark;

  ThemeMode get mode => switch (this) {
    ThemePreference.system => ThemeMode.system,
    ThemePreference.light => ThemeMode.light,
    ThemePreference.dark => ThemeMode.dark,
  };

  /// Whether the dark theme is on screen with this preference.
  bool get isDark => switch (this) {
    ThemePreference.system =>
      PlatformDispatcher.instance.platformBrightness == Brightness.dark,
    ThemePreference.light => false,
    ThemePreference.dark => true,
  };
}

final themePreferenceProvider =
    NotifierProvider<ThemePreferenceNotifier, ThemePreference>(
      ThemePreferenceNotifier.new,
    );

/// Saved on the device; follows the system until the user picks one.
class ThemePreferenceNotifier extends Notifier<ThemePreference> {
  static const _key = 'theme';

  @override
  ThemePreference build() {
    final saved = ref.read(sharedPreferencesProvider).getString(_key);
    return ThemePreference.values.asNameMap()[saved] ?? ThemePreference.system;
  }

  void set(ThemePreference preference) {
    state = preference;
    unawaited(
      ref.read(sharedPreferencesProvider).setString(_key, preference.name),
    );
  }

  /// Voice "modo escuro / claro": flips what is on screen now.
  void toggle() =>
      set(state.isDark ? ThemePreference.light : ThemePreference.dark);
}
