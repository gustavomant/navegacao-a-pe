import 'package:caminhar/features/bus/bus_model.dart';
import 'package:maplibre_gl/maplibre_gl.dart';
import 'package:material_ui/material_ui.dart';

/// Which set of external systems serves a place.
enum Region {
  /// Santo André and the ABC region (EMTU, SA Trans).
  abc,

  /// City of São Paulo (SPTrans, GeoSampa).
  capital;

  static Region of(LatLng point) {
    // Rough bounding box of the city of São Paulo.
    final inCapital =
        point.latitude > -23.62 &&
        point.latitude < -23.35 &&
        point.longitude > -46.83 &&
        point.longitude < -46.36;
    return inCapital ? Region.capital : Region.abc;
  }
}

@immutable
class Place {
  const Place({
    required this.name,
    required this.position,
    this.address = '',
  });

  final String name;
  final LatLng position;
  final String address;
}

/// Slope, stairs and sidewalk information for a route.
@immutable
class TerrainInfo {
  const TerrainInfo({required this.maxSlopePercent, required this.hasStairs});

  final int maxSlopePercent;
  final bool hasStairs;
}

@immutable
class Fare {
  const Fare({required this.price, required this.cards});

  final double price;
  final List<FareCard> cards;
}

/// Photo, credit and body colors that help recognize a vehicle.
@immutable
class VehicleMedia {
  const VehicleMedia({
    required this.photoAsset,
    required this.photoCredit,
    required this.bodyColors,
  });

  final String photoAsset;
  final String photoCredit;
  final List<Color> bodyColors;
}
