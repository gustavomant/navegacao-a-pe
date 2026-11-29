import 'package:caminhar/features/bus/bus_model.dart';
import 'package:material_ui/material_ui.dart';

/// Lines checked on primary sources (Nov 2026):
/// - EMTU, itinerary and timetable of lines 284 and 285
///   (emtu.sp.gov.br/passe/itinerario.htm?numlinha=284 / 285): operator Next
///   Mobilidade (Corredor ABD), fare R$ 6,35, 284 takes 25 min end to end and
///   does not run on Sundays and holidays; 285 runs every day.
/// - Next Mobilidade, corredorabd.nextmobilidade.com.br/linhas and
///   /tarifas-e-horarios: "284 São Mateus > Santo André",
///   "285 São Mateus > Ferrazópolis", R$ 6,35 (in force since 06/01/2026).
/// Both lines run from Santo André (Parada Bangu, near UFABC) to Terminal
/// São Mateus on the same corridor stretch, about 21 of the 25 min.
///
/// Not published by the operator, so the app says "sem informação": air
/// conditioning and USB chargers. The corridor runs a mix of trolleybuses and
/// diesel buses (the app says so) and trolleybuses are being repainted light
/// green since 2026; the photos show Corredor ABD trolleybuses in the white
/// and green livery, with fleet numbers, plates, line numbers and fare
/// stickers blurred (they are not necessarily the line shown). There is no
/// freely licensed photo of the inside: the gallery shows both outside
/// photos (same model and livery) on both lines, in the same order.
/// Arrival times and crowding are simulated estimates.

/// BOM card shown on board in official photos; TOP sells tickets on the
/// operator's site ("Compre sua passagem").
const _abdCards = [FareCard.bom, FareCard.top];
const _photoAAsset = 'assets/buses/trolleybus_abd_a.jpg';
const _photoACredit = 'Bruna Cardoso Lopes · CC BY-SA 4.0 · editada';
const _photoBAsset = 'assets/buses/trolleybus_abd_b.jpg';
const _photoBCredit = 'Rafael Delazari · CC BY 2.0 · editada';
const _trolleyColors = [
  Color(0xFFF5F5F5),
  Color(0xFF2E7D3A),
  Color(0xFF263238),
];
const _trolleyGreen = Color(0xFF2E7D3A);

/// Stop near UFABC, towards Terminal São Mateus (Corredor ABD).
const demoBuses = <BusArrival>[
  BusArrival(
    id: 'abd-284',
    line: '284',
    headsign: 'Terminal São Mateus',
    photoAsset: _photoAAsset,
    photoCredit: _photoACredit,
    morePhotos: [(_photoBAsset, _photoBCredit)],
    bodyColors: _trolleyColors,
    lineColor: _trolleyGreen,
    minutes: 4,
    rideMinutes: 21,
    lowFloor: true,
    trolleybus: true,
    colorDescriptionKey: BusColorDescription.greenWhite,
    occupancy: Occupancy.medium,
    fare: 6.35,
    fareCards: _abdCards,
    charger: Charger.unknown,
    airConditioning: null,
    transfers: 0,
    noSundayService: true,
  ),
  BusArrival(
    id: 'abd-285',
    line: '285',
    headsign: 'Terminal São Mateus',
    photoAsset: _photoAAsset,
    photoCredit: _photoACredit,
    morePhotos: [(_photoBAsset, _photoBCredit)],
    bodyColors: _trolleyColors,
    lineColor: Color(0xFF1B5E20),
    minutes: 9,
    rideMinutes: 21,
    lowFloor: true,
    trolleybus: true,
    colorDescriptionKey: BusColorDescription.greenWhite,
    occupancy: Occupancy.low,
    fare: 6.35,
    fareCards: _abdCards,
    charger: Charger.unknown,
    airConditioning: null,
    transfers: 0,
  ),
];

/// Every bus the prototype knows, for lookups by id.
const allBuses = demoBuses;

BusArrival busById(String id) =>
    allBuses.firstWhere((bus) => bus.id == id, orElse: () => allBuses.first);
