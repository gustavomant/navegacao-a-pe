import 'package:caminhar/features/bus/bus_model.dart';
import 'package:caminhar/features/profiles/profiles_providers.dart';
import 'package:caminhar/features/scenarios/scenarios_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// "I want to sit" for this session. Null = follow the active profile.
/// Default profiles are permanent, so the T6 chip never edits them.
final seatOverrideProvider = NotifierProvider<SeatOverrideNotifier, bool?>(
  SeatOverrideNotifier.new,
);

class SeatOverrideNotifier extends Notifier<bool?> {
  @override
  bool? build() {
    // A different profile resets the override.
    ref.watch(activeProfileProvider.select((profile) => profile.key));
    return null;
  }

  void set({required bool seat}) => state = seat;
}

/// Seat preference in effect: session override or the active profile.
final prefersSeatProvider = Provider<bool>(
  (ref) =>
      ref.watch(seatOverrideProvider) ??
      ref.watch(activeProfileProvider.select((profile) => profile.prefersSeat)),
);

final rankedBusesProvider = Provider<List<BusArrival>>((ref) {
  final prefersSeat = ref.watch(prefersSeatProvider);
  final fewerTransfers = ref.watch(
    activeProfileProvider.select((profile) => profile.fewerTransfers),
  );
  final buses = [...ref.watch(selectedScenarioProvider).buses]
    ..sort(
      (a, b) =>
          busScore(
            a,
            prefersSeat: prefersSeat,
            fewerTransfers: fewerTransfers,
          ).compareTo(
            busScore(
              b,
              prefersSeat: prefersSeat,
              fewerTransfers: fewerTransfers,
            ),
          ),
    );
  return buses;
});

/// Cost in minute-equivalents (lower is better). The profile only changes
/// weights: every bus stays in the list, just in another order.
double busScore(
  BusArrival bus, {
  required bool prefersSeat,
  required bool fewerTransfers,
}) {
  const transferPenalty = 4.0;
  const fewerTransfersPenalty = 15.0;
  const crowdPenalty = 12.0;
  return bus.minutes +
      bus.rideMinutes +
      bus.transfers *
          (fewerTransfers ? fewerTransfersPenalty : transferPenalty) +
      (prefersSeat ? bus.occupancy.index * crowdPenalty : 0);
}

final selectedBusProvider = NotifierProvider<SelectedBusNotifier, BusArrival>(
  SelectedBusNotifier.new,
);

class SelectedBusNotifier extends Notifier<BusArrival> {
  @override
  BusArrival build() => ref.watch(rankedBusesProvider).first;

  void select(BusArrival bus) => state = bus;
}
