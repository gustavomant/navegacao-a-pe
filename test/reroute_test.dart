import 'package:caminhar/features/profiles/profile_model.dart';
import 'package:caminhar/features/routes/route_model.dart';
import 'package:caminhar/features/scenarios/scenarios_data.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:maplibre_gl/maplibre_gl.dart';

void main() {
  final route = scenarios.first.routes.ofKind(RouteKind.fast);

  test('offset moves the point by the given distance', () {
    final p = route.points.first;
    final moved = Geo.offset(p, 90, 40);
    expect(Geo.distance(p, moved), closeTo(40, 0.5));
    final (index, meters) = Geo.nearest(route.points, route.points[50]);
    expect(index, 50);
    expect(meters, 0);
  });

  test('off-route distance is measured to the segment, not the vertex', () {
    const a = LatLng(-23.6, -46.5);
    final b = Geo.offset(a, 90, 400);
    final middle = Geo.offset(a, 90, 200);
    final beside = Geo.offset(middle, 0, 10);
    // 200 m from both vertices, but only 10 m from the street.
    expect(Geo.distanceToLine([a, b], beside), closeTo(10, 0.5));
  });

  test('rejoining starts where the user is and keeps what lies ahead', () {
    final here = Geo.offset(route.points[100], 0, 50);
    final rejoined = route.rejoinFrom(here, 101);
    expect(rejoined.points.first, here);
    expect(rejoined.points[1], route.points[101]);
    expect(rejoined.points.length, route.points.length - 100);
    expect(rejoined.distanceMeters, lessThan(route.distanceMeters));
    expect(rejoined.steps.first.maneuver, Maneuver.depart);
    // Stretches ahead are kept on the new indexes; those behind are gone.
    for (final hazard in rejoined.hazards) {
      expect(
        rejoined.points[hazard.startIndex],
        route.points[hazard.startIndex + 100],
      );
    }
    expect(rejoined.hazards.length, route.hazards.length);
    expect(
      rejoined.highlights.length,
      route.highlights.where((h) => h.endIndex > 101).length,
    );
  });

  test('stretches are announced only for the criteria of the profile', () {
    final safeNight = RouteProfile.presets[RouteProfileId.safeNight]!;
    final fast = RouteProfile.presets[RouteProfileId.fast]!;
    final green = RouteProfile.presets[RouteProfileId.green]!;
    const lit = RouteHighlight(
      kind: HighlightKind.lit,
      startIndex: 1,
      endIndex: 2,
      meters: 10,
    );
    const trees = RouteHighlight(
      kind: HighlightKind.trees,
      startIndex: 1,
      endIndex: 2,
      meters: 10,
    );
    expect(lit.mattersFor(safeNight), isTrue);
    expect(lit.mattersFor(fast), isFalse);
    expect(trees.mattersFor(green), isTrue);
    expect(trees.mattersFor(safeNight), isFalse);
  });
}
