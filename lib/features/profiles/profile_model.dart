import 'package:caminhar/features/profiles/profile_schedule.dart';
import 'package:flutter/foundation.dart';

enum RouteProfileId {
  safeNight,
  accessible,
  balanced,
  fast,

  /// Likes tree-lined streets and parks.
  green,

  /// Created by the user, with a name and weekly schedules.
  custom;

  static const presets = [safeNight, accessible, balanced, fast, green];
}

/// Walking criteria the user can express (closes the gulf of execution).
@immutable
class RouteProfile {
  const RouteProfile({
    required this.id,
    required this.prefersLitStreets,
    required this.avoidStairs,
    required this.maxSlopePercent,
    required this.prefersBusyStreets,
    required this.maxExtraMinutes,
    this.prefersSeat = false,
    this.fewerTransfers = false,
    this.prefersGreenery = false,
    this.customId,
    this.name,
    this.schedules = const [],
  });

  factory RouteProfile.fromJson(Map<String, dynamic> json) => RouteProfile(
    id: RouteProfileId.custom,
    customId: json['id'] as String,
    name: json['name'] as String,
    prefersLitStreets: json['lit'] as bool,
    avoidStairs: json['noStairs'] as bool,
    maxSlopePercent: (json['slope'] as num).toDouble(),
    prefersBusyStreets: json['busy'] as bool,
    maxExtraMinutes: (json['extra'] as num).toDouble(),
    prefersSeat: json['seat'] as bool,
    fewerTransfers: json['fewerTransfers'] as bool? ?? false,
    prefersGreenery: json['green'] as bool? ?? false,
    schedules: [
      for (final item in (json['schedules'] as List<dynamic>))
        ProfileSchedule.fromJson(item as Map<String, dynamic>),
    ],
  );

  static const presets = <RouteProfileId, RouteProfile>{
    RouteProfileId.safeNight: RouteProfile(
      id: RouteProfileId.safeNight,
      prefersLitStreets: true,
      avoidStairs: false,
      maxSlopePercent: 10,
      prefersBusyStreets: true,
      maxExtraMinutes: 8,
      fewerTransfers: true,
    ),
    RouteProfileId.accessible: RouteProfile(
      id: RouteProfileId.accessible,
      prefersLitStreets: false,
      avoidStairs: true,
      maxSlopePercent: 5,
      prefersBusyStreets: false,
      maxExtraMinutes: 10,
      prefersSeat: true,
      fewerTransfers: true,
    ),
    RouteProfileId.balanced: RouteProfile(
      id: RouteProfileId.balanced,
      prefersLitStreets: true,
      avoidStairs: false,
      maxSlopePercent: 8,
      prefersBusyStreets: false,
      maxExtraMinutes: 4,
    ),
    RouteProfileId.fast: RouteProfile(
      id: RouteProfileId.fast,
      prefersLitStreets: false,
      avoidStairs: false,
      maxSlopePercent: 12,
      prefersBusyStreets: false,
      maxExtraMinutes: 0,
    ),
    RouteProfileId.green: RouteProfile(
      id: RouteProfileId.green,
      prefersLitStreets: false,
      avoidStairs: false,
      maxSlopePercent: 8,
      prefersBusyStreets: false,
      maxExtraMinutes: 10,
      prefersGreenery: true,
    ),
  };

  final RouteProfileId id;
  final bool prefersLitStreets;
  final bool avoidStairs;
  final double maxSlopePercent;
  final bool prefersBusyStreets;
  final double maxExtraMinutes;

  /// Prefer public transport where the passenger can sit (less crowded).
  final bool prefersSeat;

  /// Weighs public transport options with fewer transfers higher.
  final bool fewerTransfers;

  /// Weighs tree-lined streets and parks higher.
  final bool prefersGreenery;

  /// Only for [RouteProfileId.custom].
  final String? customId;
  final String? name;
  final List<ProfileSchedule> schedules;

  bool get isCustom => id == RouteProfileId.custom;

  /// Identity across presets and custom profiles.
  String get key => customId ?? id.name;

  bool appliesAt(DateTime time) => schedules.any((s) => s.contains(time));

  /// Turns these criteria into a new custom profile.
  RouteProfile asCustom({required String customId, required String name}) =>
      RouteProfile(
        id: RouteProfileId.custom,
        customId: customId,
        name: name,
        prefersLitStreets: prefersLitStreets,
        avoidStairs: avoidStairs,
        maxSlopePercent: maxSlopePercent,
        prefersBusyStreets: prefersBusyStreets,
        maxExtraMinutes: maxExtraMinutes,
        prefersSeat: prefersSeat,
        fewerTransfers: fewerTransfers,
        prefersGreenery: prefersGreenery,
      );

  Map<String, dynamic> toJson() => {
    'id': customId,
    'name': name,
    'lit': prefersLitStreets,
    'noStairs': avoidStairs,
    'slope': maxSlopePercent,
    'busy': prefersBusyStreets,
    'extra': maxExtraMinutes,
    'seat': prefersSeat,
    'fewerTransfers': fewerTransfers,
    'green': prefersGreenery,
    'schedules': [for (final s in schedules) s.toJson()],
  };

  /// Start of the default period containing [time]: night 18h–6h, day 6h–18h.
  static DateTime periodStart(DateTime time) {
    if (time.hour >= 18) {
      return DateTime(time.year, time.month, time.day, 18);
    }
    if (time.hour < 6) {
      return DateTime(time.year, time.month, time.day - 1, 18);
    }
    return DateTime(time.year, time.month, time.day, 6);
  }

  /// Default profile for the time of day (night = 18h to 6h).
  static RouteProfileId forTime(DateTime time) {
    final isNight = time.hour >= 18 || time.hour < 6;
    return isNight ? RouteProfileId.safeNight : RouteProfileId.balanced;
  }

  RouteProfile copyWith({
    bool? prefersLitStreets,
    bool? avoidStairs,
    double? maxSlopePercent,
    bool? prefersBusyStreets,
    double? maxExtraMinutes,
    bool? prefersSeat,
    bool? fewerTransfers,
    bool? prefersGreenery,
    String? name,
    List<ProfileSchedule>? schedules,
  }) {
    return RouteProfile(
      id: id,
      prefersLitStreets: prefersLitStreets ?? this.prefersLitStreets,
      avoidStairs: avoidStairs ?? this.avoidStairs,
      maxSlopePercent: maxSlopePercent ?? this.maxSlopePercent,
      prefersBusyStreets: prefersBusyStreets ?? this.prefersBusyStreets,
      maxExtraMinutes: maxExtraMinutes ?? this.maxExtraMinutes,
      prefersSeat: prefersSeat ?? this.prefersSeat,
      fewerTransfers: fewerTransfers ?? this.fewerTransfers,
      prefersGreenery: prefersGreenery ?? this.prefersGreenery,
      customId: customId,
      name: name ?? this.name,
      schedules: schedules ?? this.schedules,
    );
  }
}
