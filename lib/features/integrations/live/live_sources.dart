import 'dart:async';
import 'dart:convert';

import 'package:caminhar/features/integrations/contracts.dart';
import 'package:caminhar/features/integrations/integration_models.dart';
import 'package:caminhar/features/integrations/sourced.dart';
import 'package:caminhar/features/routes/route_model.dart';
import 'package:http/http.dart' as http;
import 'package:maplibre_gl/maplibre_gl.dart';

// Live adapters. Built only with --dart-define=DATA_MODE=live; the classroom
// demo uses the bundled data. Both services are free and need no key.

const _timeout = Duration(seconds: 6);

/// Generic client name; no personal data goes in requests.
const _headers = {'User-Agent': 'caminhar-prototype'};

/// Geocoding with Nominatim (OpenStreetMap). Usage policy: at most one
/// request per second, so calls are spaced out.
class NominatimPlaceSearch implements PlaceSearch {
  NominatimPlaceSearch(this._client);

  final http.Client _client;
  DateTime _last = DateTime.fromMillisecondsSinceEpoch(0);

  @override
  String get name => 'Nominatim · OpenStreetMap';

  @override
  Future<List<Place>> search(String query, {LatLng? near}) async {
    if (query.trim().length < 3) {
      return const [];
    }
    final wait = const Duration(seconds: 1) - DateTime.now().difference(_last);
    if (wait > Duration.zero) {
      await Future<void>.delayed(wait);
    }
    _last = DateTime.now();
    final uri = Uri.https('nominatim.openstreetmap.org', '/search', {
      'q': query,
      'format': 'jsonv2',
      'limit': '6',
      'countrycodes': 'br',
      'accept-language': 'pt-BR',
      if (near != null)
        'viewbox':
            '${near.longitude - 0.4},${near.latitude + 0.4},'
            '${near.longitude + 0.4},${near.latitude - 0.4}',
    });
    final response = await _client
        .get(uri, headers: _headers)
        .timeout(_timeout);
    if (response.statusCode != 200) {
      throw http.ClientException('Nominatim ${response.statusCode}', uri);
    }
    final results = jsonDecode(response.body) as List<dynamic>;
    return [
      for (final item in results.cast<Map<String, dynamic>>())
        Place(
          name: (item['name'] as String?)?.isNotEmpty ?? false
              ? item['name'] as String
              : (item['display_name'] as String).split(',').first,
          address: (item['display_name'] as String)
              .split(',')
              .skip(1)
              .take(2)
              .join(',')
              .trim(),
          position: LatLng(
            double.parse(item['lat'] as String),
            double.parse(item['lon'] as String),
          ),
        ),
    ];
  }
}

/// Walking routes from the public OSRM foot server (routing.openstreetmap.de).
/// OSRM knows the streets, not lighting or slope: those come back missing.
class OsrmWalkRouting implements WalkRouting {
  const OsrmWalkRouting(this._client);

  final http.Client _client;

  static const _kinds = [RouteKind.fast, RouteKind.safe, RouteKind.accessible];

  @override
  String get name => 'OSRM · OpenStreetMap';

  @override
  Future<List<WalkRoute>> routes(LatLng from, LatLng to) async {
    final uri = Uri.https(
      'routing.openstreetmap.de',
      '/routed-foot/route/v1/foot/'
          '${from.longitude},${from.latitude};${to.longitude},${to.latitude}',
      {
        'overview': 'full',
        'geometries': 'geojson',
        'steps': 'true',
        'alternatives': '3',
      },
    );
    final response = await _client
        .get(uri, headers: _headers)
        .timeout(_timeout);
    if (response.statusCode != 200) {
      throw http.ClientException('OSRM ${response.statusCode}', uri);
    }
    final body = jsonDecode(response.body) as Map<String, dynamic>;
    final routes =
        (body['routes'] as List<dynamic>).cast<Map<String, dynamic>>().toList()
          ..sort(
            (a, b) => (a['distance'] as num).compareTo(b['distance'] as num),
          );
    return [
      for (final (index, route) in routes.take(_kinds.length).indexed)
        _toWalkRoute(route, _kinds[index]),
    ];
  }

  static WalkRoute _toWalkRoute(Map<String, dynamic> json, RouteKind kind) {
    final coordinates =
        ((json['geometry'] as Map<String, dynamic>)['coordinates']
                as List<dynamic>)
            .cast<List<dynamic>>();
    final points = [
      for (final c in coordinates)
        LatLng((c[1] as num).toDouble(), (c[0] as num).toDouble()),
    ];
    final steps = <RouteStep>[];
    for (final leg
        in (json['legs'] as List<dynamic>).cast<Map<String, dynamic>>()) {
      for (final step
          in (leg['steps'] as List<dynamic>).cast<Map<String, dynamic>>()) {
        final maneuver = step['maneuver'] as Map<String, dynamic>;
        final location = (maneuver['location'] as List<dynamic>).cast<num>();
        final at = LatLng(location[1].toDouble(), location[0].toDouble());
        var nearest = 0;
        for (var i = 1; i < points.length; i++) {
          if (Geo.distance(points[i], at) < Geo.distance(points[nearest], at)) {
            nearest = i;
          }
        }
        steps.add(
          RouteStep(
            street: step['name'] as String? ?? '',
            maneuver: _maneuver(
              maneuver['type'] as String,
              maneuver['modifier'] as String?,
            ),
            pointIndex: nearest,
          ),
        );
      }
    }
    return WalkRoute(
      kind: kind,
      minutes: ((json['duration'] as num) / 60).ceil(),
      distanceMeters: (json['distance'] as num).round(),
      points: points,
      steps: steps,
      litPercent: 0,
      busy: Level.low,
      maxSlopePercent: 0,
      hasStairs: false,
      attributeStatus: DataStatus.missing,
    );
  }

  static Maneuver _maneuver(String type, String? modifier) {
    if (type == 'depart') {
      return Maneuver.depart;
    }
    if (type == 'arrive') {
      return Maneuver.arrive;
    }
    return switch (modifier) {
      'left' => Maneuver.left,
      'right' => Maneuver.right,
      'slight left' => Maneuver.slightLeft,
      'slight right' => Maneuver.slightRight,
      'sharp left' => Maneuver.sharpLeft,
      'sharp right' => Maneuver.sharpRight,
      _ => Maneuver.straight,
    };
  }
}
