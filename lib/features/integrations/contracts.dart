import 'package:caminhar/features/bus/bus_model.dart';
import 'package:caminhar/features/integrations/integration_models.dart';
import 'package:caminhar/features/integrations/sourced.dart';
import 'package:caminhar/features/routes/route_model.dart';
import 'package:maplibre_gl/maplibre_gl.dart';

// One interface per kind of external data. Each external system (OSRM,
// Nominatim, SPTrans, GeoSampa...) is one implementation; the app only talks
// to these interfaces. See INTEGRATIONS.md for the full list.

/// Finds places by name (geocoding).
abstract interface class PlaceSearch {
  String get name;

  Future<List<Place>> search(String query, {LatLng? near});
}

/// Walking routes with turn-by-turn steps. Attributes it cannot provide
/// (lighting, slope...) come back as [DataStatus.missing].
abstract interface class WalkRouting {
  String get name;

  Future<List<WalkRoute>> routes(LatLng from, LatLng to);
}

/// Street lighting along a route.
abstract interface class LightingSource {
  String get name;

  Future<Sourced<int>> litPercent(WalkRoute route);
}

/// Slope, stairs and sidewalk accessibility along a route.
abstract interface class TerrainSource {
  String get name;

  Future<Sourced<TerrainInfo>> terrain(WalkRoute route);
}

/// How busy the streets are (open shops, people around) at a given time.
abstract interface class StreetActivitySource {
  String get name;

  Future<Sourced<Level>> activity(WalkRoute route, DateTime time);
}

/// Lines and arrival times at a stop.
abstract interface class TransitArrivals {
  String get name;

  Future<List<BusArrival>> arrivals(Place stop);
}

/// How crowded a vehicle is (chance of getting a seat).
abstract interface class OccupancySource {
  String get name;

  Future<Sourced<Occupancy>> occupancy(BusArrival bus, DateTime time);
}

/// Fare and accepted cards.
abstract interface class FareSource {
  String get name;

  Sourced<Fare> fare(BusArrival bus);
}

/// Photo and colors of the vehicle.
abstract interface class VehicleMediaSource {
  String get name;

  Sourced<VehicleMedia> media(BusArrival bus);
}
