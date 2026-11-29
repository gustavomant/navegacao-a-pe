import 'package:flutter_riverpod/flutter_riverpod.dart';

/// How the user goes. Running and bicycle use the walking routes and
/// criteria; only the times change.
enum TripMode {
  walk,
  run,
  bike,
  transit;

  /// Modes that share the walking routes (the "active" select).
  static const active = [walk, run, bike];

  /// Time compared with walking (≈ 4.5 km/h): running ≈ 10 km/h, bicycle
  /// ≈ 15 km/h. Only walking learns a personal pace.
  double get timeFactor => switch (this) {
    TripMode.run => 0.45,
    TripMode.bike => 0.3,
    TripMode.walk || TripMode.transit => 1,
  };
}

/// Walk or bike on the routes screen (public transport has its own screen).
final tripModeProvider = NotifierProvider<TripModeNotifier, TripMode>(
  TripModeNotifier.new,
);

class TripModeNotifier extends Notifier<TripMode> {
  @override
  TripMode build() => TripMode.walk;

  void set(TripMode mode) => state = mode;
}
