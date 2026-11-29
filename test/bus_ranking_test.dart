import 'package:caminhar/features/bus/bus_data.dart';
import 'package:caminhar/features/bus/bus_model.dart';
import 'package:caminhar/features/bus/bus_providers.dart';
import 'package:flutter_test/flutter_test.dart';

/// Same bus with other arrival, ride and transfers (hypothetical options).
BusArrival _variant(
  BusArrival base, {
  required int minutes,
  required int ride,
  required int transfers,
}) => BusArrival(
  id: '${base.id}-$transfers',
  line: base.line,
  headsign: base.headsign,
  photoAsset: base.photoAsset,
  photoCredit: base.photoCredit,
  interiorAsset: base.interiorAsset,
  interiorCredit: base.interiorCredit,
  bodyColors: base.bodyColors,
  lineColor: base.lineColor,
  minutes: minutes,
  rideMinutes: ride,
  lowFloor: base.lowFloor,
  colorDescriptionKey: base.colorDescriptionKey,
  occupancy: base.occupancy,
  fare: base.fare,
  fareCards: base.fareCards,
  charger: base.charger,
  airConditioning: base.airConditioning,
  transfers: transfers,
);

void main() {
  test('fewer transfers weighs direct buses higher, never removes any', () {
    final base = demoBuses.first;
    final direct = _variant(base, minutes: 11, ride: 41, transfers: 0);
    final transfer = _variant(base, minutes: 2, ride: 44, transfers: 1);
    double score(BusArrival bus, {required bool fewer}) =>
        busScore(bus, prefersSeat: false, fewerTransfers: fewer);
    expect(
      score(transfer, fewer: false),
      lessThan(score(direct, fewer: false)),
    );
    expect(score(direct, fewer: true), lessThan(score(transfer, fewer: true)));
  });

  test('demo lines are the verified Corredor ABD lines', () {
    expect(demoBuses.map((b) => b.line), ['284', '285']);
    expect(demoBuses.every((b) => b.fare == 6.35), isTrue);
  });
}
