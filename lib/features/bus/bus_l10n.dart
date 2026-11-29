import 'package:caminhar/core/l10n.dart';
import 'package:caminhar/features/bus/bus_model.dart';
import 'package:intl/intl.dart';

extension BusColorDescriptionPresentation on BusColorDescription {
  String label(AppLocalizations l10n) => switch (this) {
    BusColorDescription.whiteRedBlue => l10n.busColorWhiteRedBlue,
    BusColorDescription.greenWhite => l10n.busColorGreenWhite,
    BusColorDescription.blueSilver => l10n.busColorBlueSilver,
    BusColorDescription.yellowSilver => l10n.busColorYellowSilver,
    BusColorDescription.whiteBlue => l10n.busColorWhiteBlue,
  };
}

extension OccupancyPresentation on Occupancy {
  String label(AppLocalizations l10n) => switch (this) {
    Occupancy.low => l10n.occupancyLow,
    Occupancy.medium => l10n.occupancyMedium,
    Occupancy.high => l10n.occupancyHigh,
  };
}

extension FareCardPresentation on FareCard {
  String label(AppLocalizations l10n) => switch (this) {
    FareCard.bilheteUnico => l10n.cardBilheteUnico,
    FareCard.bom => l10n.cardBom,
    FareCard.top => l10n.cardTop,
    FareCard.saMunicipal => l10n.cardSaMunicipal,
    FareCard.contactless => l10n.cardContactless,
    FareCard.cash => l10n.cardCash,
  };
}

String formatFare(double fare) =>
    NumberFormat.currency(locale: 'pt_BR', symbol: r'R$').format(fare);

extension ChargerPresentation on Charger {
  String label(AppLocalizations l10n) => switch (this) {
    Charger.unknown => l10n.chargerUnknown,
    Charger.none => l10n.chargerNone,
    Charger.usbA => l10n.chargerUsbA,
    Charger.usbC => l10n.chargerUsbC,
    Charger.usbAandC => l10n.chargerUsbAandC,
  };
}
