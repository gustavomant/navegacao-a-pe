import 'package:caminhar/features/profiles/profile_model.dart';
import 'package:caminhar/features/routes/route_model.dart';
import 'package:caminhar/features/scenarios/scenarios_data.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final routes = scenarios.first.routes;
  final dangerous = routes.firstWhere((r) => r.dangerCount > 0);
  final fastest = routes.map((r) => r.minutes).reduce((a, b) => a < b ? a : b);

  double penaltyFor(RouteProfileId id) {
    final profile = RouteProfile.presets[id]!;
    final withHazards = dangerous.scoreFor(profile, fastestMinutes: fastest);
    final without = WalkRoute(
      kind: dangerous.kind,
      minutes: dangerous.minutes,
      distanceMeters: dangerous.distanceMeters,
      points: dangerous.points,
      steps: dangerous.steps,
      litPercent: dangerous.litPercent,
      treePercent: dangerous.treePercent,
      busy: dangerous.busy,
      maxSlopePercent: dangerous.maxSlopePercent,
      hasStairs: dangerous.hasStairs,
    ).scoreFor(profile, fastestMinutes: fastest);
    return without - withHazards;
  }

  test('dangerous stretches weigh more for safety-minded profiles', () {
    expect(
      penaltyFor(RouteProfileId.safeNight),
      greaterThan(penaltyFor(RouteProfileId.fast)),
    );
    expect(penaltyFor(RouteProfileId.fast), greaterThan(0));
  });

  test('the tree-lined profile prefers the route with most trees', () {
    final green = RouteProfile.presets[RouteProfileId.green]!;
    final best = [...routes]
      ..sort(
        (a, b) => b
            .scoreFor(green, fastestMinutes: fastest)
            .compareTo(a.scoreFor(green, fastestMinutes: fastest)),
      );
    final mostTrees = routes.reduce(
      (a, b) => a.treePercent >= b.treePercent ? a : b,
    );
    expect(best.first.kind, mostTrees.kind);
  });
}
