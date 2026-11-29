import 'package:caminhar/core/router.dart';
import 'package:caminhar/features/scenarios/scenario_model.dart';
import 'package:caminhar/features/scenarios/scenarios_data.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Origin/destination pair the user is planning. Starts at Santo André →
/// UFABC, the scenario from the user research.
final selectedScenarioProvider =
    NotifierProvider<SelectedScenarioNotifier, Scenario>(
      SelectedScenarioNotifier.new,
    );

class SelectedScenarioNotifier extends Notifier<Scenario> {
  @override
  Scenario build() => scenarios.first;

  void select(Scenario scenario) => state = scenario;

  void selectId(String id) => state = scenarioById(id);
}

/// First screen for a trip: walking routes, or walk + transit when far.
String tripRouteFor(Scenario scenario) =>
    scenario.prefersTransit ? AppRoutes.bus : AppRoutes.routes;
