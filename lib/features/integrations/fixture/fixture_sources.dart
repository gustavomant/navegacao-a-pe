import 'package:caminhar/features/bus/bus_model.dart';
import 'package:caminhar/features/integrations/contracts.dart';
import 'package:caminhar/features/integrations/integration_models.dart';
import 'package:caminhar/features/integrations/sourced.dart';
import 'package:caminhar/features/routes/route_model.dart';
import 'package:caminhar/features/scenarios/scenario_model.dart';
import 'package:maplibre_gl/maplibre_gl.dart';

// Implementations backed by data bundled in the app. They keep the classroom
// demo working offline and are the fallback when a live source fails.

const _simulated = 'Simulação do protótipo';

/// Searches the places of the bundled scenarios.
class FixturePlaceSearch implements PlaceSearch {
  const FixturePlaceSearch(this.scenarios);

  final List<Scenario> scenarios;

  @override
  String get name => 'Locais salvos no app';

  @override
  Future<List<Place>> search(String query, {LatLng? near}) async {
    final q = _fold(query);
    return [
      for (final scenario in scenarios)
        if (q.isEmpty ||
            _fold('${scenario.destination.name} ${scenario.area}').contains(q))
          scenario.destination,
    ];
  }
}

/// Returns the pre-generated OSRM routes of the matching scenario.
class FixtureWalkRouting implements WalkRouting {
  const FixtureWalkRouting(this.scenarios);

  final List<Scenario> scenarios;

  @override
  String get name => 'OSRM · salvo no app';

  @override
  Future<List<WalkRoute>> routes(LatLng from, LatLng to) async {
    for (final scenario in scenarios) {
      if (Geo.distance(scenario.origin.position, from) < 400 &&
          Geo.distance(scenario.destination.position, to) < 400) {
        return scenario.routes;
      }
    }
    return const [];
  }
}

/// Reads the simulated lighting stored with each route.
class FixtureLighting implements LightingSource {
  const FixtureLighting();

  @override
  String get name => _simulated;

  @override
  Future<Sourced<int>> litPercent(WalkRoute route) async => Sourced(
    value: route.litPercent,
    status: route.attributeStatus,
    source: name,
  );
}

/// Reads the simulated slope and stairs stored with each route.
class FixtureTerrain implements TerrainSource {
  const FixtureTerrain();

  @override
  String get name => _simulated;

  @override
  Future<Sourced<TerrainInfo>> terrain(WalkRoute route) async => Sourced(
    value: TerrainInfo(
      maxSlopePercent: route.maxSlopePercent,
      hasStairs: route.hasStairs,
    ),
    status: route.attributeStatus,
    source: name,
  );
}

/// Reads the simulated street activity stored with each route.
class FixtureActivity implements StreetActivitySource {
  const FixtureActivity();

  @override
  String get name => _simulated;

  @override
  Future<Sourced<Level>> activity(WalkRoute route, DateTime time) async =>
      Sourced(value: route.busy, status: route.attributeStatus, source: name);
}

/// For places where no open source exists (e.g. street lighting in the ABC).
class NoLightingData implements LightingSource {
  const NoLightingData();

  @override
  String get name => 'Sem fonte aberta para esta região';

  @override
  Future<Sourced<int>> litPercent(WalkRoute route) async =>
      Sourced.missing(name);
}

/// Placeholder until the Overpass/OpenTopoData adapter exists.
class NoTerrainData implements TerrainSource {
  const NoTerrainData();

  @override
  String get name => 'Sem dados de terreno';

  @override
  Future<Sourced<TerrainInfo>> terrain(WalkRoute route) async =>
      Sourced.missing(name);
}

/// Placeholder until the Overpass opening-hours adapter exists.
class NoActivityData implements StreetActivitySource {
  const NoActivityData();

  @override
  String get name => 'Sem dados de movimento';

  @override
  Future<Sourced<Level>> activity(WalkRoute route, DateTime time) async =>
      Sourced.missing(name);
}

/// Bundled arrivals for the stop closest to the requested one.
class FixtureTransit implements TransitArrivals {
  const FixtureTransit(this.scenarios);

  final List<Scenario> scenarios;

  @override
  String get name => 'Horários de exemplo';

  @override
  Future<List<BusArrival>> arrivals(Place stop) async {
    var best = scenarios.first;
    for (final scenario in scenarios) {
      if (Geo.distance(scenario.origin.position, stop.position) <
          Geo.distance(best.origin.position, stop.position)) {
        best = scenario;
      }
    }
    return best.buses;
  }
}

/// No open API publishes bus occupancy: this is an estimate by time of day.
class EstimatedOccupancy implements OccupancySource {
  const EstimatedOccupancy();

  @override
  String get name => 'Estimativa por horário';

  @override
  Future<Sourced<Occupancy>> occupancy(BusArrival bus, DateTime time) async =>
      Sourced(value: bus.occupancy, status: DataStatus.estimated, source: name);
}

/// Fares rarely have an API; they change by decree, so a table is enough.
class StaticFareTable implements FareSource {
  const StaticFareTable();

  @override
  String get name => 'Tabela de tarifas (SPTrans, EMTU, SA Trans)';

  @override
  Sourced<Fare> fare(BusArrival bus) => Sourced(
    value: Fare(price: bus.fare, cards: bus.fareCards),
    status: DataStatus.available,
    source: name,
  );
}

/// Photos bundled in assets/buses (Wikimedia Commons, see README credits).
class BundledMedia implements VehicleMediaSource {
  const BundledMedia();

  @override
  String get name => 'Wikimedia Commons';

  @override
  Sourced<VehicleMedia> media(BusArrival bus) => Sourced(
    value: VehicleMedia(
      photoAsset: bus.photoAsset,
      photoCredit: bus.photoCredit,
      bodyColors: bus.bodyColors,
    ),
    status: DataStatus.available,
    source: name,
  );
}

String _fold(String input) {
  const from = 'áàâãäéèêëíìîïóòôõöúùûüç';
  const to = 'aaaaaeeeeiiiiooooouuuuc';
  final buffer = StringBuffer();
  for (final char in input.toLowerCase().trim().split('')) {
    final index = from.indexOf(char);
    buffer.write(index >= 0 ? to[index] : char);
  }
  return buffer.toString();
}
