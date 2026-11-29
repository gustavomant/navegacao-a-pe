import 'dart:io';

import 'package:caminhar/features/integrations/live/live_sources.dart';
import 'package:caminhar/features/integrations/sourced.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:maplibre_gl/maplibre_gl.dart';

// Hits the real services: LIVE=1 flutter test test/live_sources_test.dart
void main() {
  final skip = Platform.environment['LIVE'] != '1';
  final client = http.Client();
  tearDownAll(client.close);

  test('Nominatim finds Pinacoteca', () async {
    final places = await NominatimPlaceSearch(
      client,
    ).search('Pinacoteca', near: const LatLng(-23.55, -46.63));
    expect(places, isNotEmpty);
    expect(places.first.position.latitude, closeTo(-23.53, 0.1));
  }, skip: skip);

  test('OSRM returns walking routes with missing attributes', () async {
    final routes = await OsrmWalkRouting(client).routes(
      const LatLng(-23.55039, -46.63308),
      const LatLng(-23.53432, -46.63386),
    );
    expect(routes, isNotEmpty);
    expect(routes.first.steps.length, greaterThan(2));
    expect(routes.first.attributeStatus, DataStatus.missing);
  }, skip: skip);
}
