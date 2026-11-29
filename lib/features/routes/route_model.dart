import 'dart:math' as math;

import 'package:caminhar/features/integrations/sourced.dart';
import 'package:caminhar/features/profiles/profile_model.dart';
import 'package:flutter/foundation.dart';
import 'package:maplibre_gl/maplibre_gl.dart';

enum Maneuver {
  depart,
  left,
  right,
  slightLeft,
  slightRight,
  sharpLeft,
  sharpRight,
  straight,
  arrive;

  bool get isLeft => this == left || this == slightLeft || this == sharpLeft;

  bool get isRight =>
      this == right || this == slightRight || this == sharpRight;
}

@immutable
class RouteStep {
  const RouteStep({
    required this.street,
    required this.maneuver,
    required this.pointIndex,
  });

  final String street;
  final Maneuver maneuver;

  /// Index in [WalkRoute.points] where the maneuver happens.
  final int pointIndex;
}

enum RouteKind { safe, accessible, fast }

enum Level { low, medium, high }

/// What makes a stretch of the route worth a heads-up.
enum HazardKind {
  /// Few street lights (the route card already shows the lit share).
  lowLight,

  /// Marked as dangerous (e.g. reports from other users).
  danger,
}

/// Stretch of a route the user is warned about, on the list and while
/// walking. Navigation never stops for it: it only alerts.
@immutable
class RouteHazard {
  const RouteHazard({
    required this.kind,
    required this.startIndex,
    required this.endIndex,
    required this.meters,
  });

  final HazardKind kind;
  final int startIndex;
  final int endIndex;
  final int meters;

  /// Same stretch on a route whose point indexes moved by [by].
  RouteHazard shifted(int by) => RouteHazard(
    kind: kind,
    startIndex: math.max(1, startIndex + by),
    endIndex: endIndex + by,
    meters: meters,
  );
}

/// What the active profile chose this route for, stretch by stretch.
enum HighlightKind { lit, busy, trees, noStairs, gentleSlope }

/// Stretch that matches a walking criterion; announced while walking when
/// it matters for the active profile.
@immutable
class RouteHighlight {
  const RouteHighlight({
    required this.kind,
    required this.startIndex,
    required this.endIndex,
    required this.meters,
  });

  final HighlightKind kind;
  final int startIndex;
  final int endIndex;
  final int meters;

  /// Whether [profile] asked for this kind of stretch.
  bool mattersFor(RouteProfile profile) => switch (kind) {
    HighlightKind.lit => profile.prefersLitStreets,
    HighlightKind.busy => profile.prefersBusyStreets,
    HighlightKind.trees => profile.prefersGreenery,
    HighlightKind.noStairs => profile.avoidStairs,
    HighlightKind.gentleSlope => profile.maxSlopePercent <= 6,
  };

  RouteHighlight shifted(int by) => RouteHighlight(
    kind: kind,
    startIndex: math.max(1, startIndex + by),
    endIndex: endIndex + by,
    meters: meters,
  );
}

@immutable
class WalkRoute {
  const WalkRoute({
    required this.kind,
    required this.minutes,
    required this.distanceMeters,
    required this.points,
    required this.steps,
    required this.litPercent,
    required this.busy,
    this.treePercent = 0,
    required this.maxSlopePercent,
    required this.hasStairs,
    this.hazards = const [],
    this.highlights = const [],
    this.attributeStatus = DataStatus.available,
    this.via,
    this.elevations = const [],
  });

  final RouteKind kind;
  final int minutes;
  final int distanceMeters;
  final List<LatLng> points;
  final List<RouteStep> steps;
  final int litPercent;

  /// Share of the route along trees or parks (0 when unknown).
  final int treePercent;
  final Level busy;
  final int maxSlopePercent;
  final bool hasStairs;

  /// Stretches to warn about, ordered along the route.
  final List<RouteHazard> hazards;

  /// Stretches matching walking criteria, ordered along the route.
  final List<RouteHighlight> highlights;

  int get dangerCount =>
      hazards.where((h) => h.kind == HazardKind.danger).length;

  /// Whether lighting, slope and activity came from a source. When
  /// [DataStatus.missing], the numbers above are neutral placeholders.
  final DataStatus attributeStatus;

  /// Street that explains the route, when OSM step names are not enough.
  final String? via;

  /// Terrain elevation (m) per point, from SRTM. Empty when unknown.
  final List<double> elevations;

  /// Slope (%) of the [windowMeters] before point [index], or null when
  /// there is no elevation data.
  double? slopeAt(
    int index,
    List<double> cumulative, {
    double windowMeters = 40,
  }) {
    if (elevations.length != points.length || index <= 0) {
      return null;
    }
    var start = index;
    while (start > 0 && cumulative[index] - cumulative[start] < windowMeters) {
      start--;
    }
    final run = cumulative[index] - cumulative[start];
    if (run < 5) {
      return null;
    }
    // SRTM (30 m) is noisy on viaducts and bridges: clamp to a plausible
    // range for a street.
    final slope = (elevations[index] - elevations[start]) / run * 100;
    return slope.clamp(-20, 20).toDouble();
  }

  WalkRoute withAttributes({
    required int litPercent,
    required Level busy,
    int? treePercent,
    required int maxSlopePercent,
    required bool hasStairs,
    required DataStatus status,
  }) => WalkRoute(
    kind: kind,
    minutes: minutes,
    distanceMeters: distanceMeters,
    points: points,
    steps: steps,
    litPercent: litPercent,
    treePercent: treePercent ?? this.treePercent,
    busy: busy,
    maxSlopePercent: maxSlopePercent,
    hasStairs: hasStairs,
    hazards: hazards,
    highlights: highlights,
    attributeStatus: status,
    via: via,
    elevations: elevations,
  );

  /// This route from point [index] on, starting at [from]: where the user
  /// is after leaving the planned path (the recalculated route).
  WalkRoute rejoinFrom(LatLng from, int index) {
    final start = index.clamp(1, points.length - 1);
    final shift = 1 - start;
    final newPoints = [from, ...points.sublist(start)];
    final total = Geo.cumulative(newPoints).last;
    final oldTotal = Geo.cumulative(points).last;
    final ahead = steps.where((s) => s.pointIndex >= start).toList();
    return WalkRoute(
      kind: kind,
      minutes: math.max(1, (minutes * total / oldTotal).round()),
      distanceMeters: total.round(),
      points: newPoints,
      steps: [
        RouteStep(
          street: ahead.isEmpty ? '' : ahead.first.street,
          maneuver: Maneuver.depart,
          pointIndex: 0,
        ),
        for (final step in ahead)
          RouteStep(
            street: step.street,
            maneuver: step.maneuver,
            pointIndex: step.pointIndex + shift,
          ),
      ],
      litPercent: litPercent,
      treePercent: treePercent,
      busy: busy,
      maxSlopePercent: maxSlopePercent,
      hasStairs: hasStairs,
      hazards: [
        for (final h in hazards)
          if (h.endIndex > start) h.shifted(shift),
      ],
      highlights: [
        for (final h in highlights)
          if (h.endIndex > start) h.shifted(shift),
      ],
      attributeStatus: attributeStatus,
      via: via,
      elevations: elevations.length == points.length
          ? [elevations[start], ...elevations.sublist(start)]
          : const [],
    );
  }

  RouteProfileId get bestFor => switch (kind) {
    RouteKind.safe => RouteProfileId.safeNight,
    RouteKind.accessible => RouteProfileId.accessible,
    RouteKind.fast => RouteProfileId.fast,
  };

  /// How well this route matches [profile]; higher is better. Profiles only
  /// weight the routes (never hide one): every route stays in the list.
  double scoreFor(RouteProfile profile, {int? fastestMinutes}) {
    const litWeight = 1 / 6;
    const treeWeight = 1 / 4;
    const busyWeight = 4.0;
    const stairsPenalty = 30.0;
    const slopeWeight = 4.0;
    const extraTimeWeight = 2.0;
    const matchBonus = 6.0;
    // A dangerous stretch weighs much more for safety-minded profiles.
    const dangerPenalty = 6.0;
    const safetyDangerPenalty = 25.0;
    const lowLightPenalty = 10.0;
    var score = -minutes.toDouble();
    if (profile.prefersLitStreets) {
      score += litPercent * litWeight;
    }
    if (profile.prefersGreenery) {
      score += treePercent * treeWeight;
    }
    if (profile.prefersBusyStreets) {
      score += busy.index * busyWeight;
    }
    if (profile.avoidStairs && hasStairs) {
      score -= stairsPenalty;
    }
    if (maxSlopePercent > profile.maxSlopePercent) {
      score -= (maxSlopePercent - profile.maxSlopePercent) * slopeWeight;
    }
    if (fastestMinutes != null) {
      final over = minutes - fastestMinutes - profile.maxExtraMinutes;
      if (over > 0) {
        score -= over * extraTimeWeight;
      }
    }
    final safetyMinded =
        profile.prefersLitStreets || profile.prefersBusyStreets;
    for (final hazard in hazards) {
      switch (hazard.kind) {
        case HazardKind.danger:
          score -= safetyMinded ? safetyDangerPenalty : dangerPenalty;
        case HazardKind.lowLight:
          if (profile.prefersLitStreets) {
            score -= lowLightPenalty;
          }
      }
    }
    if (bestFor == profile.id) {
      score += matchBonus;
    }
    return score;
  }
}

extension WalkRouteList on List<WalkRoute> {
  /// Route of [kind], or the first one when this scenario has no such kind.
  WalkRoute ofKind(RouteKind kind) =>
      firstWhere((route) => route.kind == kind, orElse: () => first);
}

/// Geo helpers used by the navigation simulation.
abstract final class Geo {
  static const _earthRadius = 6371000.0;

  static double distance(LatLng a, LatLng b) {
    final lat1 = _rad(a.latitude);
    final lat2 = _rad(b.latitude);
    final dLat = lat2 - lat1;
    final dLon = _rad(b.longitude - a.longitude);
    final h =
        math.pow(math.sin(dLat / 2), 2) +
        math.cos(lat1) * math.cos(lat2) * math.pow(math.sin(dLon / 2), 2);
    return 2 * _earthRadius * math.asin(math.sqrt(h));
  }

  /// Bearing in degrees (0 = north, clockwise).
  static double bearing(LatLng a, LatLng b) {
    final lat1 = _rad(a.latitude);
    final lat2 = _rad(b.latitude);
    final dLon = _rad(b.longitude - a.longitude);
    final y = math.sin(dLon) * math.cos(lat2);
    final x =
        math.cos(lat1) * math.sin(lat2) -
        math.sin(lat1) * math.cos(lat2) * math.cos(dLon);
    return (_deg(math.atan2(y, x)) + 360) % 360;
  }

  /// Nearest point of [points] to [p]: its index and distance in meters.
  static (int, double) nearest(List<LatLng> points, LatLng p) {
    var best = 0;
    var bestMeters = double.infinity;
    for (var i = 0; i < points.length; i++) {
      final meters = distance(points[i], p);
      if (meters < bestMeters) {
        best = i;
        bestMeters = meters;
      }
    }
    return (best, bestMeters);
  }

  /// Distance in meters from [p] to the polyline [points] (to the closest
  /// segment, not just the closest vertex: OSRM leaves long straight
  /// stretches with few points). Local flat projection, fine for a walk.
  static double distanceToLine(List<LatLng> points, LatLng p) {
    if (points.length < 2) {
      return points.isEmpty ? double.infinity : distance(points.first, p);
    }
    const metersPerLat = _earthRadius * math.pi / 180;
    final metersPerLon = metersPerLat * math.cos(_rad(p.latitude));
    double x(LatLng q) => (q.longitude - p.longitude) * metersPerLon;
    double y(LatLng q) => (q.latitude - p.latitude) * metersPerLat;
    var best = double.infinity;
    for (var i = 1; i < points.length; i++) {
      final ax = x(points[i - 1]);
      final ay = y(points[i - 1]);
      final dx = x(points[i]) - ax;
      final dy = y(points[i]) - ay;
      final length2 = dx * dx + dy * dy;
      final t = length2 == 0
          ? 0.0
          : ((-ax * dx - ay * dy) / length2).clamp(0.0, 1.0);
      final cx = ax + t * dx;
      final cy = ay + t * dy;
      best = math.min(best, math.sqrt(cx * cx + cy * cy));
    }
    return best;
  }

  /// Point [meters] away from [p] towards [bearingDegrees].
  static LatLng offset(LatLng p, double bearingDegrees, double meters) {
    final d = meters / _earthRadius;
    final b = _rad(bearingDegrees);
    final lat1 = _rad(p.latitude);
    final lon1 = _rad(p.longitude);
    final lat2 = math.asin(
      math.sin(lat1) * math.cos(d) + math.cos(lat1) * math.sin(d) * math.cos(b),
    );
    final lon2 =
        lon1 +
        math.atan2(
          math.sin(b) * math.sin(d) * math.cos(lat1),
          math.cos(d) - math.sin(lat1) * math.sin(lat2),
        );
    return LatLng(_deg(lat2), _deg(lon2));
  }

  static LatLng lerp(LatLng a, LatLng b, double t) => LatLng(
    a.latitude + (b.latitude - a.latitude) * t,
    a.longitude + (b.longitude - a.longitude) * t,
  );

  /// Cumulative distance in meters for every point.
  static List<double> cumulative(List<LatLng> points) {
    final result = <double>[0];
    for (var i = 1; i < points.length; i++) {
      result.add(result.last + distance(points[i - 1], points[i]));
    }
    return result;
  }

  static double _rad(double deg) => deg * math.pi / 180;

  static double _deg(double rad) => rad * 180 / math.pi;
}
