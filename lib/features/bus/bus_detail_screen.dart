import 'dart:async';

import 'package:caminhar/core/l10n.dart';
import 'package:caminhar/core/router.dart';
import 'package:caminhar/core/theme.dart';
import 'package:caminhar/core/tokens.dart';
import 'package:caminhar/features/bus/bus_data.dart';
import 'package:caminhar/features/bus/bus_l10n.dart';
import 'package:caminhar/features/bus/bus_model.dart';
import 'package:caminhar/features/bus/widgets/bus_widgets.dart';
import 'package:caminhar/features/scenarios/scenarios_providers.dart';
import 'package:caminhar/shared/feedback/feedback_providers.dart';
import 'package:caminhar/shared/widgets/back_to.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// T6 detail – "look for the white bus with a red stripe".
class BusDetailScreen extends ConsumerWidget {
  const BusDetailScreen({super.key, required this.busId});

  final String busId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final bus = busById(busId);
    final colors = context.colors;
    final description = bus.colorDescriptionKey.label(l10n);
    // Same place as the back arrow: the bus list.
    return BackTo(
      target: AppRoutes.bus,
      child: Scaffold(
        body: CustomScrollView(
          slivers: [
            SliverAppBar(
              expandedHeight: 300,
              pinned: true,
              stretch: true,
              backgroundColor: bus.lineColor,
              foregroundColor: Colors.white,
              leading: IconButton(
                tooltip: l10n.back,
                onPressed: () => context.canPop()
                    ? context.pop()
                    : context.go(AppRoutes.bus),
                icon: const Icon(Icons.arrow_back_rounded),
              ),
              flexibleSpace: FlexibleSpaceBar(
                stretchModes: const [StretchMode.zoomBackground],
                background: BusPhoto(bus: bus, height: 300, gallery: true),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.all(Space.md),
              sliver: SliverList.list(
                children: [
                  LedSign(bus: bus),
                  const SizedBox(height: Space.lg),
                  Text(
                    l10n.lookForTitle,
                    style: context.text.labelLarge?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  Text(
                    description,
                    style: context.text.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ).animate().fadeIn().slideX(begin: -0.1),
                  if (bus.trolleybus) ...[
                    const SizedBox(height: Space.sm),
                    TrolleybusBadge(bus: bus, showFleetNote: true),
                  ],
                  const SizedBox(height: Space.md),
                  Row(
                    children: [
                      BusSwatches(bus: bus, size: 44),
                      const SizedBox(width: Space.md),
                      LineBadge(bus: bus, large: true),
                    ],
                  ),
                  const SizedBox(height: Space.lg),
                  _InfoSection(
                    title: l10n.onBoardTitle,
                    child: BusAmenities(bus: bus),
                  ),
                  const SizedBox(height: Space.md),
                  _InfoSection(
                    title: l10n.occupancyTitle,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        OccupancyIndicator(
                          occupancy: bus.occupancy,
                          large: true,
                        ),
                        const SizedBox(height: Space.xs),
                        Text(
                          l10n.occupancyEstimated,
                          style: context.text.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: Space.md),
                  _InfoSection(
                    title: l10n.fareTitle,
                    trailing: formatFare(bus.fare),
                    child: FareCardChips(cards: bus.fareCards),
                  ),
                  const SizedBox(height: Space.lg),
                  _Timeline(bus: bus),
                  const SizedBox(height: Space.lg),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: bus.lineColor,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () {
                      final feedback = ref.read(feedbackProvider);
                      unawaited(feedback.haptic(HapticCue.success));
                      unawaited(
                        feedback.speak(
                          l10n.busAlertSpeech(
                            bus.line,
                            description,
                            bus.minutes,
                          ),
                        ),
                      );
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          behavior: SnackBarBehavior.floating,
                          content: Text(l10n.busAlertSet(bus.line)),
                        ),
                      );
                    },
                    icon: const Icon(Icons.notifications_active_rounded),
                    label: Text(l10n.busAlert),
                  ),
                  const SizedBox(height: Space.md),
                  Text(
                    l10n.busIllustrativeNote,
                    style: context.text.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoSection extends StatelessWidget {
  const _InfoSection({required this.title, required this.child, this.trailing});

  final String title;
  final String? trailing;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(Space.md),
      decoration: BoxDecoration(
        color: context.colors.surfaceContainer,
        borderRadius: BorderRadius.circular(Radii.lg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: context.text.labelLarge?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ),
              if (trailing != null)
                Text(
                  trailing!,
                  style: context.text.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
            ],
          ),
          const SizedBox(height: Space.sm),
          child,
        ],
      ),
    ).animate().fadeIn(duration: Motion.medium).slideY(begin: 0.15);
  }
}

class _Timeline extends ConsumerWidget {
  const _Timeline({required this.bus});

  final BusArrival bus;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scenario = ref.watch(selectedScenarioProvider);
    final l10n = context.l10n;
    final items = <(IconData, String, String)>[
      (
        Icons.directions_walk_rounded,
        l10n.timelineWalkToStop(scenario.origin.name),
        l10n.minutesShort(3),
      ),
      (
        Icons.hourglass_bottom_rounded,
        l10n.timelineWait,
        l10n.minutesShort(bus.minutes),
      ),
      (
        Icons.directions_bus_rounded,
        l10n.timelineRide(bus.line, scenario.destination.name),
        l10n.minutesShort(bus.rideMinutes),
      ),
      (
        Icons.school_rounded,
        l10n.timelineWalkToUfabc(scenario.destination.name),
        l10n.minutesShort(2),
      ),
    ];
    return Column(
      children: [
        for (final (index, (icon, title, time)) in items.indexed)
          Row(
                children: [
                  Column(
                    children: [
                      CircleAvatar(
                        radius: 18,
                        backgroundColor: index == 2
                            ? bus.lineColor
                            : context.colors.surfaceContainerHigh,
                        child: Icon(
                          icon,
                          size: 18,
                          color: index == 2
                              ? Colors.white
                              : context.colors.onSurfaceVariant,
                        ),
                      ),
                      if (index < items.length - 1)
                        Container(
                          width: 3,
                          height: Space.lg,
                          color: index == 1
                              ? bus.lineColor
                              : context.colors.outlineVariant,
                        ),
                    ],
                  ),
                  const SizedBox(width: Space.md),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: Space.lg),
                      child: Text(title, style: context.text.bodyLarge),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(bottom: Space.lg),
                    child: Text(
                      time,
                      style: context.text.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              )
              .animate(delay: Motion.stagger * index)
              .fadeIn()
              .slideX(begin: 0.15, curve: Motion.emphasized),
      ],
    );
  }
}
