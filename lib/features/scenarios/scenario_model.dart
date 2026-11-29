import 'package:caminhar/features/bus/bus_model.dart';
import 'package:caminhar/features/integrations/integration_models.dart';
import 'package:caminhar/features/integrations/sourced.dart';
import 'package:caminhar/features/routes/route_model.dart';
import 'package:material_ui/material_ui.dart';

/// An origin–destination pair with its walking routes and nearby buses.
@immutable
class Scenario {
  const Scenario({
    required this.id,
    required this.area,
    required this.icon,
    required this.origin,
    required this.destination,
    required this.routes,
    required this.buses,
    required this.routesSource,
    this.routesStatus = DataStatus.available,
  });

  final String id;

  /// Neighborhood shown under the destination, e.g. "Centro".
  final String area;
  final IconData icon;
  final Place origin;
  final Place destination;
  final List<WalkRoute> routes;
  final List<BusArrival> buses;

  /// System the routes came from, shown in T2 (heuristic P8).
  final String routesSource;
  final DataStatus routesStatus;

  /// Above this walking distance (~40 min) the trip opens with transit.
  static const transitThresholdMeters = 3000;

  Region get region => Region.of(destination.position);

  /// Long walk: start from the walk + transit options (profiles do not
  /// distinguish walking from riding; distance decides the first view).
  bool get prefersTransit => shortestMeters > transitThresholdMeters;

  int get shortestMeters => routes
      .map((route) => route.distanceMeters)
      .reduce((a, b) => a < b ? a : b);
}
