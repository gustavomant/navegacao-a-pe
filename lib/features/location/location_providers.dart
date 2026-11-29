import 'package:caminhar/core/prefs.dart';
import 'package:caminhar/features/integrations/integration_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maplibre_gl/maplibre_gl.dart';
import 'package:permission_handler/permission_handler.dart';

/// Position used for every trip. The app asks for the real location
/// permission, but for the classroom demo the reading is overridden at
/// runtime with this point, so routes always start at the user.
const simulatedLocation = Place(
  name: 'UFABC – Campus Santo André',
  position: LatLng(-23.64466, -46.52842),
  address: 'Av. dos Estados, 5001',
);

/// Current position of the user (simulated, see [simulatedLocation]).
final userLocationProvider = Provider<Place>((ref) => simulatedLocation);

/// Whether the user accepted the terms of use (saved on the device).
final termsAcceptedProvider = NotifierProvider<TermsAcceptedNotifier, bool>(
  TermsAcceptedNotifier.new,
);

class TermsAcceptedNotifier extends Notifier<bool> {
  static const _key = 'terms_accepted';

  @override
  bool build() => ref.read(sharedPreferencesProvider).getBool(_key) ?? false;

  Future<void> accept() async {
    state = true;
    await ref.read(sharedPreferencesProvider).setBool(_key, true);
  }
}

/// Asks the system for the location permission. Whatever the answer, the
/// demo keeps using [simulatedLocation].
Future<bool> requestLocationPermission() async {
  final status = await Permission.locationWhenInUse.request();
  return status.isGranted || status.isLimited;
}
