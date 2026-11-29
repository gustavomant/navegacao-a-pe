import 'dart:math' as math;

import 'package:flutter/foundation.dart';

/// How fast this user walks compared with the average pedestrian used by
/// the router. 1.10 = takes 10 % longer. Learned locally, never uploaded.
@immutable
class PersonalPace {
  const PersonalPace({this.factor = 1, this.walks = 0});

  factory PersonalPace.fromJson(Map<String, dynamic> json) => PersonalPace(
    factor: (json['factor'] as num).toDouble(),
    walks: json['walks'] as int,
  );

  /// Weight of a new walk in the moving average.
  static const _learningRate = 0.3;

  final double factor;
  final int walks;

  bool get isPersonal => walks > 0;

  /// Signed difference from the average, in percent (+8 = 8 % slower).
  int get percentVsAverage => ((factor - 1) * 100).round();

  /// Router estimate adjusted to this user.
  int adjust(int minutes) => math.max(1, (minutes * factor).round());

  /// Learns from a walk: [ratio] = time taken / router estimate.
  PersonalPace learn(double ratio) {
    final clamped = ratio.clamp(0.6, 1.6);
    return PersonalPace(
      factor: walks == 0
          ? clamped
          : factor * (1 - _learningRate) + clamped * _learningRate,
      walks: walks + 1,
    );
  }

  Map<String, dynamic> toJson() => {'factor': factor, 'walks': walks};
}

/// Slope measured under the walker. Kept on the device to improve the
/// slope classification of each stretch (crowdsourced terrain data).
@immutable
class SlopeSample {
  const SlopeSample({
    required this.scenarioId,
    required this.routeKind,
    required this.pointIndex,
    required this.slopePercent,
    required this.speedKmh,
    required this.at,
  });

  factory SlopeSample.fromJson(Map<String, dynamic> json) => SlopeSample(
    scenarioId: json['scenario'] as String,
    routeKind: json['route'] as String,
    pointIndex: json['point'] as int,
    slopePercent: (json['slope'] as num).toDouble(),
    speedKmh: (json['speed'] as num).toDouble(),
    at: DateTime.parse(json['at'] as String),
  );

  final String scenarioId;
  final String routeKind;
  final int pointIndex;
  final double slopePercent;
  final double speedKmh;
  final DateTime at;

  Map<String, dynamic> toJson() => {
    'scenario': scenarioId,
    'route': routeKind,
    'point': pointIndex,
    'slope': slopePercent,
    'speed': speedKmh,
    'at': at.toIso8601String(),
  };
}
