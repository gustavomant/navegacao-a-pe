import 'package:caminhar/core/l10n.dart';
import 'package:caminhar/core/router.dart';
import 'package:caminhar/core/tokens.dart';
import 'package:caminhar/features/navigation/navigation_providers.dart';
import 'package:caminhar/features/pace/pace_providers.dart';
import 'package:caminhar/features/profiles/profiles_providers.dart';
import 'package:caminhar/features/scenarios/scenarios_data.dart';
import 'package:caminhar/features/scenarios/scenarios_providers.dart';
import 'package:caminhar/features/settings/widgets/theme_selector.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Hidden presenter menu (long press on the active profile badge).
Future<void> showDemoMenu(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (context) => const _DemoMenu(),
  );
}

class _DemoMenu extends ConsumerWidget {
  const _DemoMenu();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final current = ref.watch(selectedScenarioProvider);
    final screens = <(String, String)>[
      ('T1 · ${l10n.demoHome}', AppRoutes.home),
      ('T2 · ${l10n.demoRoutes}', AppRoutes.routes),
      (l10n.demoProfile, AppRoutes.profile),
      ('T3 · ${l10n.demoOrientation}', AppRoutes.orientation),
      ('T4 · ${l10n.demoNavigation}', AppRoutes.navigate),
      ('T5 · ${l10n.demoWarning}', AppRoutes.navigateWarning),
      ('T6 · ${l10n.demoBus}', AppRoutes.bus),
    ];
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(Space.md, 0, Space.md, Space.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.demoTitle, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: Space.md),
            const ThemeSelector(),
            const SizedBox(height: Space.sm),
            Wrap(
              spacing: Space.sm,
              children: [
                ActionChip(
                  avatar: const Icon(Icons.nightlight_round),
                  label: Text(l10n.demoClockNight),
                  onPressed: () =>
                      ref.read(clockProvider.notifier).setTime(21, 40),
                ),
                ActionChip(
                  avatar: const Icon(Icons.restart_alt_rounded),
                  label: Text(l10n.demoResetPace),
                  onPressed: () {
                    ref.read(personalPaceProvider.notifier).reset();
                    ref.read(slopeLogProvider.notifier).clear();
                  },
                ),
                ActionChip(
                  avatar: const Icon(Icons.alt_route_rounded),
                  label: Text(l10n.demoDeviate),
                  onPressed: () {
                    ref.read(navigationProvider.notifier).simulateDeviation();
                    Navigator.of(context).pop();
                  },
                ),
                ActionChip(
                  avatar: const Icon(Icons.wb_sunny_rounded),
                  label: Text(l10n.demoClockDay),
                  onPressed: () =>
                      ref.read(clockProvider.notifier).setTime(14, 10),
                ),
              ],
            ),
            const SizedBox(height: Space.sm),
            Text(
              l10n.demoScenario,
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: Space.xs),
            Wrap(
              spacing: Space.sm,
              children: [
                for (final scenario in scenarios)
                  ChoiceChip(
                    avatar: Icon(scenario.icon),
                    label: Text(scenario.destination.name),
                    selected: scenario.id == current.id,
                    onSelected: (_) => ref
                        .read(selectedScenarioProvider.notifier)
                        .select(scenario),
                  ),
              ],
            ),
            const Divider(height: Space.lg),
            for (final (label, path) in screens)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.phone_android_rounded),
                title: Text(label),
                onTap: () {
                  Navigator.of(context).pop();
                  context.go(path);
                },
              ),
          ],
        ),
      ),
    );
  }
}
