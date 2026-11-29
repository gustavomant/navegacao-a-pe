import 'package:caminhar/core/l10n.dart';
import 'package:caminhar/features/routes/route_model.dart';
import 'package:material_ui/material_ui.dart';

extension ManeuverPresentation on Maneuver {
  IconData get icon => switch (this) {
    Maneuver.depart => Icons.navigation_rounded,
    Maneuver.left => Icons.turn_left_rounded,
    Maneuver.right => Icons.turn_right_rounded,
    Maneuver.slightLeft => Icons.turn_slight_left_rounded,
    Maneuver.slightRight => Icons.turn_slight_right_rounded,
    Maneuver.sharpLeft => Icons.turn_sharp_left_rounded,
    Maneuver.sharpRight => Icons.turn_sharp_right_rounded,
    Maneuver.straight => Icons.straight_rounded,
    Maneuver.arrive => Icons.flag_rounded,
  };

  String label(AppLocalizations l10n) => switch (this) {
    Maneuver.depart => l10n.maneuverDepart,
    Maneuver.left => l10n.maneuverLeft,
    Maneuver.right => l10n.maneuverRight,
    Maneuver.slightLeft => l10n.maneuverSlightLeft,
    Maneuver.slightRight => l10n.maneuverSlightRight,
    Maneuver.sharpLeft => l10n.maneuverSharpLeft,
    Maneuver.sharpRight => l10n.maneuverSharpRight,
    Maneuver.straight => l10n.maneuverStraight,
    Maneuver.arrive => l10n.maneuverArrive,
  };
}

extension RouteStepPresentation on RouteStep {
  String streetLabel(AppLocalizations l10n) =>
      street.isEmpty ? l10n.unnamedPath : street;

  String instruction(AppLocalizations l10n) => street.isEmpty
      ? maneuver.label(l10n)
      : l10n.instructionOnStreet(maneuver.label(l10n), street);
}

extension RouteKindPresentation on RouteKind {
  /// Honest label (P8): "safest" only according to the available data.
  String title(AppLocalizations l10n) => switch (this) {
    RouteKind.safe => l10n.routeSafeTitle,
    RouteKind.accessible => l10n.routeAccessibleTitle,
    RouteKind.fast => l10n.routeFastTitle,
  };

  /// One-sentence explanation of why the route was suggested.
  String explanation(
    AppLocalizations l10n,
    int extraMinutes,
    String street,
  ) => switch (this) {
    RouteKind.safe => l10n.routeSafeExplanation(extraMinutes, street),
    RouteKind.accessible => l10n.routeAccessibleExplanation(
      extraMinutes,
      street,
    ),
    RouteKind.fast => l10n.routeFastExplanation,
  };

  IconData get icon => switch (this) {
    RouteKind.safe => Icons.lightbulb_rounded,
    RouteKind.accessible => Icons.accessible_forward_rounded,
    RouteKind.fast => Icons.bolt_rounded,
  };
}

extension LevelPresentation on Level {
  String label(AppLocalizations l10n) => switch (this) {
    Level.low => l10n.levelLow,
    Level.medium => l10n.levelMedium,
    Level.high => l10n.levelHigh,
  };
}

String formatDistance(AppLocalizations l10n, double meters) {
  if (meters >= 1000) {
    return l10n.distanceKm((meters / 1000).toStringAsFixed(1));
  }
  final rounded = meters < 100
      ? (meters / 5).round() * 5
      : (meters / 10).round() * 10;
  return l10n.distanceMeters(rounded);
}

extension WalkRouteMainStreet on WalkRoute {
  /// Named street covering the most points of the route ("Av. dos Estados").
  String get mainStreet {
    if (via case final street?) {
      return street;
    }
    final spans = <String, int>{};
    for (var i = 0; i < steps.length - 1; i++) {
      final street = steps[i].street;
      if (street.isNotEmpty) {
        final span = steps[i + 1].pointIndex - steps[i].pointIndex;
        spans[street] = (spans[street] ?? 0) + span;
      }
    }
    if (spans.isEmpty) {
      return '';
    }
    return spans.entries.reduce((a, b) => a.value >= b.value ? a : b).key;
  }
}

extension HighlightKindPresentation on HighlightKind {
  IconData get icon => switch (this) {
    HighlightKind.lit => Icons.lightbulb_rounded,
    HighlightKind.busy => Icons.storefront_rounded,
    HighlightKind.trees => Icons.park_rounded,
    HighlightKind.noStairs => Icons.accessible_forward_rounded,
    HighlightKind.gentleSlope => Icons.trending_flat_rounded,
  };

  /// Notification title, with the stretch length.
  String title(AppLocalizations l10n, int meters) => switch (this) {
    HighlightKind.lit => l10n.highlightLit(meters),
    HighlightKind.busy => l10n.highlightBusy(meters),
    HighlightKind.trees => l10n.highlightTrees(meters),
    HighlightKind.noStairs => l10n.highlightNoStairs(meters),
    HighlightKind.gentleSlope => l10n.highlightGentle(meters),
  };

  /// Same message, written to be spoken.
  String speech(AppLocalizations l10n, int meters) => switch (this) {
    HighlightKind.lit => l10n.highlightLitSpeech(meters),
    HighlightKind.busy => l10n.highlightBusySpeech(meters),
    HighlightKind.trees => l10n.highlightTreesSpeech(meters),
    HighlightKind.noStairs => l10n.highlightNoStairsSpeech,
    HighlightKind.gentleSlope => l10n.highlightGentleSpeech(meters),
  };
}
