import 'package:caminhar/features/profiles/profiles_providers.dart';
import 'package:caminhar/features/routes/route_model.dart';
import 'package:caminhar/features/scenarios/scenarios_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Routes ordered by how well they match the active profile.
final rankedRoutesProvider = Provider<List<WalkRoute>>((ref) {
  final profile = ref.watch(activeProfileProvider);
  final routes = ref.watch(selectedScenarioProvider).routes;
  final fastest = routes
      .map((route) => route.minutes)
      .reduce((a, b) => a < b ? a : b);
  double score(WalkRoute route) =>
      route.scoreFor(profile, fastestMinutes: fastest);
  // Sorting only: no route is ever filtered out by the profile.
  return [...routes]..sort((a, b) => score(b).compareTo(score(a)));
});

/// Route selected in T2. Defaults to the best match for the active profile.
final selectedRouteProvider =
    NotifierProvider<SelectedRouteNotifier, RouteKind>(
      SelectedRouteNotifier.new,
    );

class SelectedRouteNotifier extends Notifier<RouteKind> {
  @override
  RouteKind build() => ref.watch(rankedRoutesProvider).first.kind;

  void select(RouteKind kind) => state = kind;
}

final selectedWalkRouteProvider = Provider<WalkRoute>((ref) {
  final routes = ref.watch(selectedScenarioProvider).routes;
  return routes.ofKind(ref.watch(selectedRouteProvider));
});
