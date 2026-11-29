import 'dart:async';

import 'package:caminhar/core/l10n.dart';
import 'package:caminhar/core/router.dart';
import 'package:caminhar/core/theme.dart';
import 'package:caminhar/core/tokens.dart';
import 'package:caminhar/features/bus/bus_l10n.dart';
import 'package:caminhar/features/bus/bus_model.dart';
import 'package:caminhar/features/bus/bus_providers.dart';
import 'package:caminhar/features/bus/widgets/bus_widgets.dart';
import 'package:caminhar/features/profiles/widgets/profile_badge.dart';
import 'package:caminhar/features/routes/route_model.dart';
import 'package:caminhar/features/routes/widgets/route_card.dart';
import 'package:caminhar/features/scenarios/scenario_model.dart';
import 'package:caminhar/features/scenarios/scenarios_providers.dart';
import 'package:caminhar/features/scenarios/widgets/trip_mode_bar.dart';
import 'package:caminhar/features/voice/widgets/mic_fab.dart';
import 'package:caminhar/shared/widgets/back_to.dart';
import 'package:caminhar/shared/widgets/map_view.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// T6 – Walk + bus, with a real photo and the colors of each vehicle.
class BusScreen extends ConsumerWidget {
  const BusScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(selectedScenarioProvider).buses.isEmpty) {
      return const _WalkOnly();
    }
    // The map follows the theme on screen (system setting by default).
    final dark = Theme.of(context).brightness == Brightness.dark;
    final bus = ref.watch(selectedBusProvider);
    final route = ref
        .watch(selectedScenarioProvider)
        .routes
        .ofKind(RouteKind.safe);
    final height = MediaQuery.sizeOf(context).height;
    // Same place as the back arrow: home.
    return BackTo(
      target: AppRoutes.home,
      child: Scaffold(
        body: Stack(
          children: [
            Positioned.fill(
              child: MapView(
                dark: dark,
                userPosition: route.points.first,
                lines: [
                  MapLine(
                    id: 'bus-${bus.id}',
                    points: route.points,
                    color: bus.lineColor,
                    casing: Colors.white,
                    width: 7,
                  ),
                ],
                camera: MapCamera.fit(
                  route.points,
                  padding: EdgeInsets.fromLTRB(
                    Space.xl,
                    height * 0.16,
                    Space.xl,
                    height * 0.6,
                  ),
                ),
              ),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(Space.md - Space.xs),
                child: Row(
                  children: [
                    IconButton.filledTonal(
                      tooltip: context.l10n.back,
                      onPressed: () => context.go(AppRoutes.home),
                      icon: const Icon(Icons.arrow_back_rounded),
                    ),
                    const Spacer(),
                    const ProfileBadge(compact: true),
                  ],
                ),
              ),
            ),
            const _ArrivalsSheet(),
          ],
        ),
      ),
    );
  }
}

/// Destinations near UFABC are walking-only in the demo.
class _WalkOnly extends StatelessWidget {
  const _WalkOnly();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    // Same place as the back arrow: the route list.
    return BackTo(
      target: AppRoutes.routes,
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            tooltip: l10n.back,
            onPressed: () => context.go(AppRoutes.routes),
            icon: const Icon(Icons.arrow_back_rounded),
          ),
        ),
        body: Padding(
          padding: const EdgeInsets.all(Space.lg),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.directions_walk_rounded,
                size: 56,
                color: context.colors.primary,
              ),
              const SizedBox(height: Space.md),
              Text(
                l10n.walkOnlyDestination,
                textAlign: TextAlign.center,
                style: context.text.titleMedium,
              ),
              const SizedBox(height: Space.lg),
              FilledButton.icon(
                onPressed: () => context.go(AppRoutes.routes),
                icon: const Icon(Icons.directions_walk_rounded),
                label: Text(l10n.seeWalkingRoutes),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ArrivalsSheet extends ConsumerWidget {
  const _ArrivalsSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.colors;
    return DraggableScrollableSheet(
      initialChildSize: 0.62,
      minChildSize: 0.3,
      maxChildSize: 0.92,
      snap: true,
      builder: (context, scrollController) => DecoratedBox(
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(Radii.xl),
          ),
          boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 16)],
        ),
        child: ListView(
          controller: scrollController,
          padding: EdgeInsets.only(
            bottom: MediaQuery.paddingOf(context).bottom + Space.xl,
          ),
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
              padding: const EdgeInsets.symmetric(horizontal: Space.md),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          // Walk to the stop + wait + ride of the selected bus.
                          l10n.busTitle(
                            walkToStopMinutes +
                                ref.watch(selectedBusProvider).minutes +
                                ref.watch(selectedBusProvider).rideMinutes,
                          ),
                          style: context.text.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          l10n.busStopLine(
                            ref.watch(selectedScenarioProvider).origin.name,
                          ),
                          style: context.text.bodyMedium?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const MicFab(mini: true),
                ],
              ),
            ),
            const _TransitNotice(),
            const TripModeChips(onTransit: true),
            const SizedBox(height: Space.xs),
            for (final (index, bus) in ref.watch(rankedBusesProvider).indexed)
              _BusCard(key: ValueKey(bus.id), bus: bus)
                  .animate(delay: Motion.stagger * index + Motion.fast)
                  .fadeIn(duration: Motion.medium)
                  .slideY(begin: 0.25, curve: Motion.emphasized),
            Padding(
              padding: const EdgeInsets.all(Space.md),
              child: Text(
                l10n.busIllustrativeNote,
                style: context.text.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Shown when the trip opened here because the walk is long.
class _TransitNotice extends ConsumerWidget {
  const _TransitNotice();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scenario = ref.watch(selectedScenarioProvider);
    if (!scenario.prefersTransit) {
      return const SizedBox.shrink();
    }
    final l10n = context.l10n;
    final colors = context.colors;
    return Container(
      margin: const EdgeInsets.fromLTRB(Space.md, Space.sm, Space.md, 0),
      padding: const EdgeInsets.fromLTRB(
        Space.md,
        Space.xs,
        Space.xs,
        Space.xs,
      ),
      decoration: BoxDecoration(
        color: colors.secondaryContainer,
        borderRadius: BorderRadius.circular(Radii.md),
      ),
      child: Row(
        children: [
          Icon(
            Icons.directions_walk_rounded,
            color: colors.onSecondaryContainer,
          ),
          const SizedBox(width: Space.sm),
          Expanded(
            child: Text(
              l10n.transitSuggested(
                '${Scenario.transitThresholdMeters ~/ 1000} km',
              ),
              style: context.text.bodySmall?.copyWith(
                color: colors.onSecondaryContainer,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BusCard extends ConsumerStatefulWidget {
  const _BusCard({super.key, required this.bus});

  final BusArrival bus;

  @override
  ConsumerState<_BusCard> createState() => _BusCardState();
}

/// On-board details (transfers, air, charger) start collapsed.
class _BusCardState extends ConsumerState<_BusCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final bus = widget.bus;
    final l10n = context.l10n;
    final selected = ref.watch(selectedBusProvider).id == bus.id;
    final colors = context.colors;
    return AnimatedContainer(
      duration: Motion.medium,
      curve: Motion.emphasized,
      margin: const EdgeInsets.symmetric(
        horizontal: Space.md,
        vertical: Space.xs + Space.xxs,
      ),
      decoration: BoxDecoration(
        color: selected
            ? Color.alphaBlend(
                bus.lineColor.withValues(alpha: 0.10),
                colors.surface,
              )
            : colors.surfaceContainer,
        borderRadius: BorderRadius.circular(Radii.lg),
        border: Border.all(
          color: selected ? bus.lineColor : Colors.transparent,
          width: 2,
        ),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(Radii.lg),
          onTap: () {
            if (selected) {
              unawaited(context.push(AppRoutes.busDetail(bus.id)));
            } else {
              ref.read(selectedBusProvider.notifier).select(bus);
            }
          },
          child: Padding(
            padding: const EdgeInsets.all(Space.sm + Space.xs),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Same size whether selected or not: only the swipeable
                // gallery depends on the selection.
                BusPhoto(
                  bus: bus,
                  gallery: true,
                  height: Sizes.busPhotoHeight,
                ),
                const SizedBox(height: Space.sm + Space.xs),
                Row(
                  children: [
                    LineBadge(bus: bus),
                    const SizedBox(width: Space.sm),
                    Expanded(
                      child: Text(
                        bus.headsign,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    _ArrivingIn(minutes: bus.minutes),
                  ],
                ),
                if (bus.trolleybus) ...[
                  const SizedBox(height: Space.sm),
                  TrolleybusBadge(bus: bus),
                ],
                const SizedBox(height: Space.sm),
                Row(
                  children: [
                    BusSwatches(bus: bus),
                    const SizedBox(width: Space.sm),
                    Expanded(
                      child: Text(
                        l10n.lookFor(bus.colorDescriptionKey.label(l10n)),
                        style: context.text.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    if (bus.lowFloor)
                      Tooltip(
                        message: l10n.lowFloor,
                        child: Icon(
                          Icons.accessible_rounded,
                          color: colors.primary,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: Space.sm),
                _CrowdAndFare(bus: bus),
                AnimatedSize(
                  duration: Motion.medium,
                  curve: Motion.emphasized,
                  alignment: Alignment.topCenter,
                  child: _expanded
                      ? Padding(
                          padding: const EdgeInsets.only(top: Space.sm),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              BusAmenities(bus: bus),
                              if (bus.trolleybus) ...[
                                const SizedBox(height: Space.sm),
                                Text(
                                  l10n.trolleybusFleetNote,
                                  style: context.text.bodySmall?.copyWith(
                                    color: colors.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        )
                      : const SizedBox(width: double.infinity),
                ),
                ShowMoreButton(
                  expanded: _expanded,
                  onTap: () => setState(() => _expanded = !_expanded),
                ),
                if (selected)
                  Padding(
                    padding: const EdgeInsets.only(top: Space.sm),
                    child: Row(
                      children: [
                        Icon(
                          Icons.touch_app_rounded,
                          size: 16,
                          color: colors.primary,
                        ),
                        const SizedBox(width: Space.xs),
                        Text(
                          l10n.tapForDetails,
                          style: context.text.labelMedium?.copyWith(
                            color: colors.primary,
                          ),
                        ),
                      ],
                    ),
                  ).animate().fadeIn(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CrowdAndFare extends ConsumerWidget {
  const _CrowdAndFare({required this.bus});

  final BusArrival bus;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefersSeat = ref.watch(prefersSeatProvider);
    final warn = prefersSeat && !bus.occupancy.seatLikely;
    return Row(
      children: [
        Expanded(child: OccupancyIndicator(occupancy: bus.occupancy)),
        if (warn)
          Padding(
            padding: const EdgeInsets.only(right: Space.sm),
            child: Tooltip(
              message: context.l10n.seatWarning,
              child: Icon(
                Icons.warning_amber_rounded,
                color: context.maps.warning,
              ),
            ),
          ),
        Text(
          formatFare(bus.fare),
          style: context.text.titleSmall?.copyWith(fontWeight: FontWeight.w800),
        ),
      ],
    );
  }
}

class _ArrivingIn extends StatelessWidget {
  const _ArrivingIn({required this.minutes});

  final int minutes;

  @override
  Widget build(BuildContext context) {
    final soon = minutes <= 5;
    final color = soon ? context.maps.success : context.colors.onSurfaceVariant;
    final label = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.rss_feed_rounded, size: 16, color: color),
        const SizedBox(width: Space.xxs),
        Text(
          context.l10n.minutesShort(minutes),
          style: context.text.titleMedium?.copyWith(
            color: color,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
    if (!soon) {
      return label;
    }
    return label
        .animate(onPlay: (c) => c.repeat(reverse: true))
        .fade(begin: 0.55, end: 1, duration: Motion.slow);
  }
}
