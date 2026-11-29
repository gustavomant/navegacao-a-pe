import 'package:caminhar/core/l10n.dart';
import 'package:caminhar/features/pace/pace_model.dart';
import 'package:intl/intl.dart';

extension PersonalPacePresentation on PersonalPace {
  /// "8% mais lento que a média".
  String label(AppLocalizations l10n) {
    final percent = percentVsAverage;
    if (percent == 0) {
      return l10n.paceAverage;
    }
    return percent > 0 ? l10n.paceSlower(percent) : l10n.paceFaster(-percent);
  }
}

/// "+5% ↑", "−3% ↓" or "plano".
String slopeLabel(AppLocalizations l10n, double slope) {
  final rounded = slope.round();
  if (rounded == 0) {
    return l10n.slopeFlat;
  }
  return rounded > 0 ? '+$rounded% ↑' : '−${-rounded}% ↓';
}

String speedLabel(double kmh) => NumberFormat('0.0', 'pt_BR').format(kmh);
