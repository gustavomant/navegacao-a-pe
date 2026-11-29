import 'package:caminhar/features/integrations/contracts.dart';
import 'package:caminhar/features/integrations/fixture/fixture_sources.dart';
import 'package:caminhar/features/integrations/integration_models.dart';
import 'package:caminhar/features/integrations/live/live_sources.dart';
import 'package:caminhar/features/integrations/sourced.dart';
import 'package:caminhar/features/routes/route_model.dart';
import 'package:caminhar/features/scenarios/scenario_model.dart';
import 'package:caminhar/features/scenarios/scenarios_data.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';

/// `fixture` (default, offline demo) or `live` (real APIs):
/// flutter build apk --dart-define=DATA_MODE=live
const dataMode = String.fromEnvironment('DATA_MODE', defaultValue: 'fixture');

const isLiveData = dataMode == 'live';

final httpClientProvider = Provider<http.Client>((ref) {
  final client = http.Client();
  ref.onDispose(client.close);
  return client;
});

// One provider per interface. Screens depend on the interface only; adding a
// system means writing one class and choosing it here.

final placeSearchProvider = Provider<PlaceSearch>(
  (ref) => isLiveData
      ? NominatimPlaceSearch(ref.watch(httpClientProvider))
      : FixturePlaceSearch(scenarios),
);

final walkRoutingProvider = Provider<WalkRouting>(
  (ref) => isLiveData
      ? OsrmWalkRouting(ref.watch(httpClientProvider))
      : FixtureWalkRouting(scenarios),
);

/// Capital: GeoSampa adapter planned (see INTEGRATIONS.md). ABC: no open
/// lighting data is known, so live mode reports it as missing.
final lightingSourceProvider = Provider.family<LightingSource, Region>(
  (ref, region) =>
      isLiveData ? const NoLightingData() : const FixtureLighting(),
);

final terrainSourceProvider = Provider<TerrainSource>(
  (ref) => isLiveData ? const NoTerrainData() : const FixtureTerrain(),
);

final activitySourceProvider = Provider<StreetActivitySource>(
  (ref) => isLiveData ? const NoActivityData() : const FixtureActivity(),
);

/// SPTrans Olho Vivo needs a token, so arrivals stay bundled in both modes.
final transitArrivalsProvider = Provider<TransitArrivals>(
  (ref) => FixtureTransit(scenarios),
);

final occupancySourceProvider = Provider<OccupancySource>(
  (ref) => const EstimatedOccupancy(),
);

final fareSourceProvider = Provider<FareSource>(
  (ref) => const StaticFareTable(),
);

final vehicleMediaSourceProvider = Provider<VehicleMediaSource>(
  (ref) => const BundledMedia(),
);

/// Builds a scenario for any origin/destination from the configured sources:
/// routes, then lighting/terrain/activity per route, then nearby buses.
final scenarioBuilderProvider = Provider<ScenarioBuilder>(ScenarioBuilder.new);

class ScenarioBuilder {
  const ScenarioBuilder(this._ref);

  final Ref _ref;

  Future<Scenario> build(Place origin, Place destination) async {
    final routing = _ref.read(walkRoutingProvider);
    final region = Region.of(destination.position);
    final lighting = _ref.read(lightingSourceProvider(region));
    final terrain = _ref.read(terrainSourceProvider);
    final activity = _ref.read(activitySourceProvider);
    final now = DateTime.now();
    final raw = await routing.routes(origin.position, destination.position);
    if (raw.isEmpty) {
      throw StateError(
        'No route between ${origin.name} and ${destination.name}',
      );
    }
    final routes = <WalkRoute>[];
    for (final route in raw) {
      final lit = await lighting.litPercent(route);
      final ground = await terrain.terrain(route);
      final busy = await activity.activity(route, now);
      final known = lit.hasValue && ground.hasValue && busy.hasValue;
      routes.add(
        route.withAttributes(
          litPercent: lit.value ?? 0,
          busy: busy.value ?? Level.low,
          maxSlopePercent: ground.value?.maxSlopePercent ?? 0,
          hasStairs: ground.value?.hasStairs ?? false,
          status: known ? DataStatus.available : DataStatus.missing,
        ),
      );
    }
    final buses = await _ref.read(transitArrivalsProvider).arrivals(origin);
    return Scenario(
      id: 'live-${destination.position.latitude}',
      area: destination.address,
      icon: Icons.place_rounded,
      origin: origin,
      destination: destination,
      routes: routes,
      buses: buses,
      routesSource: routing.name,
    );
  }
}
