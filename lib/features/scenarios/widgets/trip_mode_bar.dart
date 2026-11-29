import 'package:caminhar/core/l10n.dart';
import 'package:caminhar/core/router.dart';
import 'package:caminhar/core/tokens.dart';
import 'package:caminhar/features/scenarios/scenarios_providers.dart';
import 'package:caminhar/features/scenarios/trip_mode.dart';
import 'package:caminhar/shared/widgets/pill_button.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

extension TripModePresentation on TripMode {
  IconData get icon => switch (this) {
    TripMode.walk => Icons.directions_walk_rounded,
    TripMode.run => Icons.directions_run_rounded,
    TripMode.bike => Icons.directions_bike_rounded,
    TripMode.transit => Icons.directions_bus_rounded,
  };

  String label(AppLocalizations l10n) => switch (this) {
    TripMode.walk => l10n.modeWalk,
    TripMode.run => l10n.modeRun,
    TripMode.bike => l10n.modeBike,
    TripMode.transit => l10n.modeBus,
  };
}

/// Two rounded buttons right above the result cards, in the lower part of
/// the screen (thumb reach): a select for walk / run / bicycle (same routes,
/// different times) and public transport.
class TripModeChips extends ConsumerWidget {
  const TripModeChips({super.key, this.onTransit = false});

  /// True on the public transport screen.
  final bool onTransit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final active = ref.watch(tripModeProvider);
    // Walking-only destinations have no bus lines in the demo.
    final hasTransit = ref.watch(
      selectedScenarioProvider.select((s) => s.buses.isNotEmpty),
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        Space.md,
        Space.xs,
        Space.md,
        Space.sm,
      ),
      child: Row(
        children: [
          Expanded(
            child: PopupMenuButton<TripMode>(
              tooltip: l10n.modeSelect,
              position: PopupMenuPosition.under,
              initialValue: active,
              onSelected: (mode) {
                ref.read(tripModeProvider.notifier).set(mode);
                context.go(AppRoutes.routes);
              },
              itemBuilder: (context) => [
                for (final mode in TripMode.active)
                  PopupMenuItem(
                    value: mode,
                    child: Row(
                      children: [
                        Icon(mode.icon),
                        const SizedBox(width: Space.sm),
                        Text(mode.label(l10n)),
                      ],
                    ),
                  ),
              ],
              child: PillButton(
                icon: active.icon,
                label: active.label(l10n),
                selected: !onTransit,
                dropdown: true,
              ),
            ),
          ),
          if (hasTransit) ...[
            const SizedBox(width: Space.sm),
            Expanded(
              child: PillButton(
                icon: TripMode.transit.icon,
                label: TripMode.transit.label(l10n),
                selected: onTransit,
                onTap: () => context.go(AppRoutes.bus),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
