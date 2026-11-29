import 'dart:async';

import 'package:caminhar/core/router.dart';
import 'package:caminhar/features/location/location_providers.dart';
import 'package:caminhar/features/navigation/navigation_providers.dart';
import 'package:caminhar/features/profiles/profile_model.dart';
import 'package:caminhar/features/profiles/profiles_providers.dart';
import 'package:caminhar/features/routes/routes_providers.dart';
import 'package:caminhar/features/scenarios/scenarios_providers.dart';
import 'package:caminhar/features/scenarios/trip_mode.dart';
import 'package:caminhar/features/settings/settings_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Applies demo parameters from a deep link and jumps to a screen.
/// Example: caminhar://app/demo?screen=t2&theme=night&time=2140&scenario=se
class DemoLinkScreen extends ConsumerStatefulWidget {
  const DemoLinkScreen({super.key, required this.params});

  final Map<String, String> params;

  @override
  ConsumerState<DemoLinkScreen> createState() => _DemoLinkScreenState();
}

class _DemoLinkScreenState extends ConsumerState<DemoLinkScreen> {
  static const _screens = {
    't1': AppRoutes.home,
    't2': AppRoutes.routes,
    'profile': AppRoutes.profile,
    't3': AppRoutes.orientation,
    't4': AppRoutes.navigate,
    't5': AppRoutes.navigateWarning,
    't6': AppRoutes.bus,
  };

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _apply());
  }

  @override
  Widget build(BuildContext context) => const Scaffold();

  void _apply() {
    final params = widget.params;
    final time = params['time'];
    if (time != null && time.length == 4) {
      ref
          .read(clockProvider.notifier)
          .setTime(
            int.parse(time.substring(0, 2)),
            int.parse(time.substring(2)),
          );
    }
    ref.read(themePreferenceProvider.notifier).set(switch (params['theme']) {
      'night' || 'dark' => ThemePreference.dark,
      'day' || 'light' => ThemePreference.light,
      _ => ThemePreference.system,
    });
    final profile = params['profile'];
    if (profile != null) {
      final id = RouteProfileId.presets.where((p) => p.name == profile);
      if (id.isNotEmpty) {
        ref.read(activeProfileProvider.notifier).select(id.first);
      }
    }
    // Presenter shortcut: demo links skip the first-launch terms screen.
    unawaited(ref.read(termsAcceptedProvider.notifier).accept());
    if (params['scenario'] case final scenario?) {
      ref.read(selectedScenarioProvider.notifier).selectId(scenario);
    }
    // Captures always start on foot.
    ref.read(tripModeProvider.notifier).set(TripMode.walk);
    final screen = params['screen'] ?? 't1';
    if (screen == 't5') {
      // T5 shows the hazard alert: use a route that has a dangerous stretch.
      final routes = ref.read(selectedScenarioProvider).routes;
      final withDanger = routes.where((r) => r.dangerCount > 0);
      if (withDanger.isNotEmpty) {
        ref.read(selectedRouteProvider.notifier).select(withDanger.first.kind);
      }
    }
    // deviate=1: the walk leaves the path after a few seconds (reroute demo).
    ref
        .read(pendingDeviationProvider.notifier)
        .set(value: params['deviate'] == '1');
    final bus = params['bus'];
    context.go(
      bus != null
          ? AppRoutes.busDetail(bus)
          : _screens[screen] ?? AppRoutes.home,
    );
  }
}
