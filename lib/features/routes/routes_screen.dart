import 'dart:async';

import 'package:caminhar/core/l10n.dart';
import 'package:caminhar/core/router.dart';
import 'package:caminhar/core/theme.dart';
import 'package:caminhar/core/tokens.dart';
import 'package:caminhar/features/integrations/sourced.dart';
import 'package:caminhar/features/pace/pace_model.dart';
import 'package:caminhar/features/pace/pace_providers.dart';
import 'package:caminhar/features/profiles/widgets/profile_badge.dart';
import 'package:caminhar/features/routes/route_model.dart';
import 'package:caminhar/features/routes/routes_providers.dart';
import 'package:caminhar/features/routes/widgets/hazard_widgets.dart';
import 'package:caminhar/features/routes/widgets/route_card.dart';
import 'package:caminhar/features/scenarios/scenarios_providers.dart';
import 'package:caminhar/features/scenarios/trip_mode.dart';
import 'package:caminhar/features/scenarios/widgets/trip_mode_bar.dart';
import 'package:caminhar/features/voice/widgets/mic_fab.dart';
import 'package:caminhar/shared/widgets/back_to.dart';
import 'package:caminhar/shared/widgets/map_view.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// T2 – Three route cards explained in one sentence.
class RoutesScreen extends ConsumerWidget {
  const RoutesScreen({super.key});

  static const _sheetFraction = 0.56;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // The map follows the theme on screen (system setting by default).
    final dark = Theme.of(context).brightness == Brightness.dark;
    final selected = ref.watch(selectedRouteProvider);
    final scenario = ref.watch(selectedScenarioProvider);
    final walkRoutes = scenario.routes;
    final current = walkRoutes.ofKind(selected);
    final height = MediaQuery.sizeOf(context).height;
    final maps = context.maps;
    final allPoints = [for (final route in walkRoutes) ...route.points];
    final ordered = [
      ...walkRoutes.where((route) => route != current),
      current,
    ];
    final lines = <MapLine>[
      for (final route in ordered)
        MapLine(
          id: '${scenario.id}-${route.kind.name}',
          points: route.points,
          color: route == current ? maps.route : maps.routeAlternative,
          casing: route == current ? maps.routeCasing : null,
          width: route == current ? 7 : 5,
          opacity: route == current ? 1 : 0.85,
        ),
      ...hazardLines(context, current, 'routes-${selected.name}'),
    ];
    // Same place as the back arrow: home.
    return BackTo(
      target: AppRoutes.home,
      child: Scaffold(
        body: Stack(
          children: [
            Positioned.fill(
              child: MapView(
                dark: dark,
                lines: lines,
                userPosition: walkRoutes.first.points.first,
                camera: MapCamera.fit(
                  allPoints,
                  padding: EdgeInsets.fromLTRB(
                    Space.xl,
                    height * 0.24,
                    Space.xl,
                    height * _sheetFraction + Space.md,
                  ),
                ),
              ),
            ),
            const SafeArea(child: _TopPanel()),
            const _RoutesSheet(fraction: _sheetFraction),
          ],
        ),
      ),
    );
  }
}

class _TopPanel extends StatelessWidget {
  const _TopPanel();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.all(Space.md - Space.xs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Material(
            color: colors.surface,
            elevation: 4,
            borderRadius: BorderRadius.circular(Radii.lg),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                Space.xs,
                Space.sm,
                Space.md,
                Space.sm,
              ),
              child: Row(
                children: [
                  IconButton(
                    tooltip: l10n.back,
                    onPressed: () => context.go(AppRoutes.home),
                    icon: const Icon(Icons.arrow_back_rounded),
                  ),
                  const _OriginDestination(),
                ],
              ),
            ),
          ).animate().fadeIn().slideY(begin: -0.3, curve: Motion.emphasized),
        ],
      ),
    );
  }
}

class _OriginDestination extends ConsumerWidget {
  const _OriginDestination();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.colors;
    final scenario = ref.watch(selectedScenarioProvider);
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.my_location_rounded, size: 16, color: colors.primary),
              const SizedBox(width: Space.sm),
              Expanded(
                child: Text(
                  scenario.origin.name,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.bodyMedium,
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(left: Space.sm - Space.xxs),
            child: SizedBox(
              height: Space.md,
              child: VerticalDivider(
                width: Space.xs,
                thickness: 2,
                color: colors.outlineVariant,
              ),
            ),
          ),
          Row(
            children: [
              Icon(Icons.place_rounded, size: 16, color: colors.error),
              const SizedBox(width: Space.sm),
              Expanded(
                child: Text(
                  scenario.destination.name,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: Space.xxs),
          Text(
            l10n.routesSourceLine(
              scenario.routesSource,
              scenario.routes.first.attributeStatus == DataStatus.missing
                  ? l10n.dataMissing
                  : l10n.dataSimulated,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.text.labelSmall?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _RoutesSheet extends ConsumerWidget {
  const _RoutesSheet({required this.fraction});

  final double fraction;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final ranked = ref.watch(rankedRoutesProvider);
    final selected = ref.watch(selectedRouteProvider);
    final learned = ref.watch(personalPaceProvider);
    final pace = ref.watch(effectivePaceProvider);
    final fastest = ref
        .watch(selectedScenarioProvider)
        .routes
        .map((route) => route.minutes)
        .reduce((a, b) => a < b ? a : b);
    final colors = context.colors;
    return DraggableScrollableSheet(
      initialChildSize: fraction,
      minChildSize: 0.3,
      maxChildSize: 0.9,
      snap: true,
      builder: (context, scrollController) => DecoratedBox(
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(Radii.xl),
          ),
          boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 16)],
        ),
        child: Column(
          children: [
            Expanded(
              child: ListView(
                controller: scrollController,
                padding: const EdgeInsets.only(bottom: Space.md),
                children: [
                  Center(
                    child: Container(
                      margin: const EdgeInsets.symmetric(
                        vertical: Space.md - Space.xs,
                      ),
                      width: Space.xl,
                      height: Space.xs,
                      decoration: BoxDecoration(
                        color: colors.outlineVariant,
                        borderRadius: BorderRadius.circular(Radii.pill),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      Space.md,
                      0,
                      Space.md,
                      Space.sm,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            switch (ref.watch(tripModeProvider)) {
                              TripMode.bike => l10n.routesTitleBike,
                              TripMode.run => l10n.routesTitleRun,
                              _ => l10n.routesTitle,
                            },
                            style: context.text.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const ProfileBadge(compact: true),
                      ],
                    ),
                  ),
                  _PaceLine(learned: learned, personal: pace.isPersonal),
                  const TripModeChips(),
                  for (final (index, route) in ranked.indexed)
                    RouteCard(
                          key: ValueKey(route.kind),
                          route: route,
                          minutes: pace.adjust(route.minutes),
                          personalPace: pace.isPersonal,
                          extraMinutes:
                              pace.adjust(route.minutes) - pace.adjust(fastest),
                          selected: route.kind == selected,
                          recommended: index == 0,
                          onTap: () => ref
                              .read(selectedRouteProvider.notifier)
                              .select(route.kind),
                        )
                        .animate(delay: Motion.stagger * index + Motion.fast)
                        .fadeIn(duration: Motion.medium)
                        .slideY(begin: 0.25, curve: Motion.emphasized),
                ],
              ),
            ),
            const _StartBar(),
          ],
        ),
      ),
    );
  }
}

/// Says how times were computed and lets the user switch back to the
/// average time once a personal pace exists.
class _PaceLine extends ConsumerWidget {
  const _PaceLine({required this.learned, required this.personal});

  final PersonalPace learned;
  final bool personal;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.colors;
    final mode = ref.watch(tripModeProvider);
    final bike = mode != TripMode.walk;
    final text = bike
        ? (mode == TripMode.run ? l10n.paceNoteRun : l10n.paceNoteBike)
        : !learned.isPersonal
        ? l10n.paceNoteDefault
        : (personal ? l10n.paceNotePersonal : l10n.paceNoteStandard);
    return Padding(
      padding: const EdgeInsets.fromLTRB(Space.md, 0, Space.sm, Space.xs),
      child: Row(
        children: [
          Icon(
            bike
                ? mode.icon
                : (personal ? Icons.person_rounded : Icons.speed_rounded),
            size: 16,
            color: colors.onSurfaceVariant,
          ),
          const SizedBox(width: Space.xs),
          Expanded(
            child: Text(
              text,
              style: context.text.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ),
          if (learned.isPersonal && !bike)
            TextButton(
              onPressed: () =>
                  ref.read(usePersonalPaceProvider.notifier).toggle(),
              child: Text(
                personal ? l10n.paceShowStandard : l10n.paceShowPersonal,
              ),
            ),
        ],
      ),
    );
  }
}

class _StartBar extends ConsumerWidget {
  const _StartBar();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final route = ref.watch(selectedWalkRouteProvider);
    final pace = ref.watch(effectivePaceProvider);
    // The app already keeps clear of the system bar: only a slim margin here.
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          Space.md,
          Space.xs,
          Space.md,
          Space.sm,
        ),
        child: Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                onPressed: () => unawaited(context.push(AppRoutes.orientation)),
                icon: const Icon(Icons.navigation_rounded),
                label: Text(l10n.startRoute(pace.adjust(route.minutes))),
              ),
            ),
            const SizedBox(width: Space.sm),
            const MicFab(mini: true),
          ],
        ),
      ),
    );
  }
}
