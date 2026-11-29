import 'package:material_ui/material_ui.dart';

/// A bus arriving at the stop, with a real photo so the user can recognize
/// it by its look and colors.
@immutable
class BusArrival {
  const BusArrival({
    required this.id,
    required this.line,
    required this.headsign,
    required this.photoAsset,
    required this.photoCredit,
    this.morePhotos = const [],
    this.interiorAsset,
    this.interiorCredit,
    required this.bodyColors,
    required this.lineColor,
    required this.minutes,
    required this.rideMinutes,
    required this.lowFloor,
    required this.colorDescriptionKey,
    required this.occupancy,
    required this.fare,
    required this.fareCards,
    required this.charger,
    required this.airConditioning,
    required this.transfers,
    this.noSundayService = false,
    this.trolleybus = false,
  });

  final String id;
  final String line;
  final String headsign;
  final String photoAsset;
  final String photoCredit;

  /// Other outside photos of the same model (asset, credit).
  final List<(String, String)> morePhotos;

  /// Last photo of the gallery: inside the vehicle. Null when there is no
  /// freely licensed photo of this vehicle's interior.
  final String? interiorAsset;
  final String? interiorCredit;

  /// Electric trolleybus (poles on the roof, overhead wires).
  final bool trolleybus;

  /// Main colors of the vehicle, from most to least visible.
  final List<Color> bodyColors;
  final Color lineColor;
  final int minutes;
  final int rideMinutes;
  final bool lowFloor;

  /// Selects the localized color description ("white with a red stripe").
  final BusColorDescription colorDescriptionKey;

  /// How full the vehicle is right now (crowding estimate).
  final Occupancy occupancy;

  /// Ticket price in BRL.
  final double fare;

  /// Payment methods accepted on board.
  final List<FareCard> fareCards;

  /// Phone charging ports on board.
  final Charger charger;

  /// Null when the operator does not say.
  final bool? airConditioning;

  /// The line does not run on Sundays and holidays (from the timetable).
  final bool noSundayService;

  /// Transfers still needed after this bus to reach the destination.
  final int transfers;

  /// Gallery: outside first (to recognize it), then inside.
  /// How many photos of [photos] show the outside.
  int get outsidePhotoCount => 1 + morePhotos.length;

  List<(String, String)> get photos => [
    (photoAsset, photoCredit),
    ...morePhotos,
    if (interiorAsset case final inside?) (inside, interiorCredit ?? ''),
  ];
}

/// USB ports for charging the phone on board.
/// [unknown] when the operator does not publish it.
enum Charger { unknown, none, usbA, usbC, usbAandC }

/// Crowding level reported for the vehicle.
enum Occupancy {
  low,
  medium,
  high;

  /// Whether the passenger is likely to find a seat.
  bool get seatLikely => this != high;
}

enum FareCard { bilheteUnico, bom, top, saMunicipal, contactless, cash }

enum BusColorDescription {
  whiteRedBlue,
  greenWhite,
  blueSilver,
  yellowSilver,
  whiteBlue,
}

/// Walk from the user to the stop, in minutes (illustrative).
const walkToStopMinutes = 3;
