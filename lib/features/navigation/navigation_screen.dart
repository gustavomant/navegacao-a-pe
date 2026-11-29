import 'dart:async';

import 'package:caminhar/core/l10n.dart';
import 'package:caminhar/core/router.dart';
import 'package:caminhar/core/theme.dart';
import 'package:caminhar/core/tokens.dart';
import 'package:caminhar/features/navigation/navigation_providers.dart';
import 'package:caminhar/features/navigation/widgets/arrival_card.dart';
import 'package:caminhar/features/navigation/widgets/cue_glow.dart';
import 'package:caminhar/features/pace/pace_l10n.dart';
import 'package:caminhar/features/profiles/profiles_providers.dart';
import 'package:caminhar/features/profiles/widgets/profile_badge.dart';
import 'package:caminhar/features/routes/route_l10n.dart';
import 'package:caminhar/features/routes/widgets/hazard_widgets.dart';
import 'package:caminhar/features/voice/widgets/mic_fab.dart';
import 'package:caminhar/shared/widgets/back_to.dart';
import 'package:caminhar/shared/widgets/map_view.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// T4 – Turn-by-turn walking guidance with audio, vibration and a big arrow.
/// T5 (missing data warning) and arrival are shown on top of it.
class NavigationScreen extends ConsumerStatefulWidget {
  const NavigationScreen({super.key, this.jumpToWarning = false});

  final bool jumpToWarning;

  @override
  ConsumerState<NavigationScreen> createState() => _NavigationScreenState();
}

class _NavigationScreenState extends ConsumerState<NavigationScreen> {
  late final NavigationNotifier _navigation = ref.read(
    navigationProvider.notifier,
  );
  int _session = -1;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _session = _navigation.start(
        jumpToWarning: widget.jumpToWarning,
      ),
    );
  }

  @override
  void dispose() {
    final navigation = _navigation;
    final session = _session;
    unawaited(
      Future<void>.microtask(() => navigation.stopSession(session)),
    );
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(navigationProvider);
    // The map follows the theme on screen (system setting by default).
    final dark = Theme.of(context).brightness == Brightness.dark;
    final maps = context.maps;
    final route = state.route;
    // A recalculated route is a new line on the map.
    final lineId = 'nav-${route.kind.name}-${state.rerouteSerial}';
    final lines = [
      MapLine(
        id: lineId,
        points: route.points,
        color: maps.route,
        casing: maps.routeCasing,
        width: 9,
      ),
      ...hazardLines(context, route, lineId),
    ];
    // Back ends the walk (dispose stops it) and returns to the route list.
    return BackTo(
      target: state.phase == NavPhase.arrived
          ? AppRoutes.home
          : AppRoutes.routes,
      child: Scaffold(
        body: Stack(
          children: [
            Positioned.fill(
              child: MapView(
                dark: dark,
                lines: lines,
                animateNewLines: false,
                userPosition: state.position,
                cameraDuration: Motion.navTick * 2,
                camera: MapCamera.follow(
                  target: state.position,
                  bearing: state.heading,
                ),
              ),
            ),
            if (state.cueSide case final side?)
              CueGlow(key: ValueKey(state.cueSerial), side: side),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(Space.sm + Space.xs),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _InstructionCard(state: state),
                    AnimatedSwitcher(
                      duration: Motion.medium,
                      child: switch (state.notice) {
                        final notice? => Padding(
                          key: ValueKey(state.noticeSerial),
                          padding: const EdgeInsets.only(top: Space.sm),
                          child: _NoticeBanner(
                            notice: notice,
                            onClose: _navigation.dismissNotice,
                          ),
                        ),
                        null => const SizedBox(width: double.infinity),
                      },
                    ),
                    const SizedBox(height: Space.sm),
                    const ProfileBadge()
                        .animate()
                        .fadeIn(delay: Motion.medium)
                        .slideX(begin: -0.3, curve: Motion.emphasized),
                  ],
                ),
              ),
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: _BottomPanel(state: state),
            ),
            if (state.phase == NavPhase.arrived) ...[
              const ModalBarrier(
                color: Colors.black45,
                dismissible: false,
              ).animate().fadeIn(duration: Motion.medium),
              Center(
                child: ArrivalCard(
                  summary: state.summary,
                  onDone: () => context.go(AppRoutes.home),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Text notification for profile tuning, leaving the path and route
/// changes. Spoken at the same time; never blocks the walk.
class _NoticeBanner extends StatelessWidget {
  const _NoticeBanner({required this.notice, required this.onClose});

  final NavNotice notice;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final (background, foreground) = switch (notice.kind) {
      NavNoticeKind.profile => (
        colors.primaryContainer,
        colors.onPrimaryContainer,
      ),
      NavNoticeKind.offRoute => (
        Color.alphaBlend(
          context.maps.warning.withValues(alpha: 0.35),
          colors.surface,
        ),
        colors.onSurface,
      ),
      NavNoticeKind.rerouted => (
        colors.tertiaryContainer,
        colors.onTertiaryContainer,
      ),
    };
    return Semantics(
      liveRegion: true,
      child: Material(
        color: background,
        elevation: 4,
        borderRadius: BorderRadius.circular(Radii.lg),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            Space.md,
            Space.sm,
            Space.xs,
            Space.sm,
          ),
          child: Row(
            children: [
              Icon(notice.icon ?? Icons.info_rounded, color: foreground),
              const SizedBox(width: Space.sm),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      notice.title,
                      style: context.text.titleSmall?.copyWith(
                        color: foreground,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      notice.body,
                      style: context.text.bodySmall?.copyWith(
                        color: foreground,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: context.l10n.close,
                onPressed: onClose,
                icon: Icon(Icons.close_rounded, color: foreground),
              ),
            ],
          ),
        ),
      ),
    ).animate().fadeIn(duration: Motion.fast).slideY(begin: -0.2);
  }
}

class _InstructionCard extends StatelessWidget {
  const _InstructionCard({required this.state});

  final NavigationState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final step = state.nextStep;
    final maps = context.maps;
    final stepIndex = state.route.steps.indexOf(step);
    return Material(
      color: maps.navCard,
      elevation: 8,
      borderRadius: BorderRadius.circular(Radii.lg),
      child: Padding(
        padding: const EdgeInsets.all(Space.md),
        child: AnimatedSwitcher(
          duration: Motion.medium,
          switchInCurve: Motion.emphasized,
          transitionBuilder: (child, animation) => FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween(
                begin: const Offset(0, 0.4),
                end: Offset.zero,
              ).animate(animation),
              child: child,
            ),
          ),
          child: Row(
            key: ValueKey(stepIndex),
            children: [
              Icon(
                    step.maneuver.icon,
                    size: Sizes.maneuverIcon,
                    color: maps.onNavCard,
                  )
                  .animate()
                  .scaleXY(
                    begin: 0.5,
                    curve: Motion.bouncy,
                    duration: Motion.slow,
                  )
                  .rotate(begin: -0.05, curve: Motion.bouncy),
              const SizedBox(width: Space.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      formatDistance(l10n, state.metersToNextStep),
                      style: context.text.headlineMedium?.copyWith(
                        color: maps.onNavCard,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      step.instruction(l10n),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.titleMedium?.copyWith(
                        color: maps.onNavCard,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ).animate().fadeIn().slideY(begin: -0.4, curve: Motion.emphasized);
  }
}

class _BottomPanel extends ConsumerWidget {
  const _BottomPanel({required this.state});

  final NavigationState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final navigation = ref.read(navigationProvider.notifier);
    final clock = ref.watch(clockProvider);
    final eta = DateFormat.Hm(
      'pt_BR',
    ).format(clock.add(Duration(minutes: state.remainingMinutes)));
    final colors = context.colors;
    return Material(
      color: colors.surface,
      elevation: 12,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(Radii.xl)),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            Space.lg,
            Space.md,
            Space.md,
            Space.md,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _LiveMeasures(state: state),
              const SizedBox(height: Space.sm),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.minutesShort(state.remainingMinutes),
                          style: context.text.headlineSmall?.copyWith(
                            color: context.maps.success,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          l10n.etaLine(
                            formatDistance(l10n, state.remainingMeters),
                            eta,
                          ),
                          style: context.text.bodyMedium?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Same gap between every button.
                  const SizedBox(width: Space.sm),
                  _RoundToggle(
                    tooltip: l10n.audioToggle,
                    icon: state.audioOn
                        ? Icons.volume_up_rounded
                        : Icons.volume_off_rounded,
                    active: state.audioOn,
                    onTap: navigation.toggleAudio,
                  ),
                  const SizedBox(width: Space.sm),
                  _RoundToggle(
                    tooltip: l10n.hapticsToggle,
                    icon: state.hapticsOn
                        ? Icons.vibration_rounded
                        : Icons.mobile_off_rounded,
                    active: state.hapticsOn,
                    onTap: navigation.toggleHaptics,
                  ),
                  const SizedBox(width: Space.sm),
                  // The mic reserves room for its listening rings; let them
                  // overflow so it takes the same space as the other buttons.
                  const SizedBox.square(
                    dimension: Sizes.touchTarget,
                    child: OverflowBox(
                      maxWidth: Sizes.touchTarget + Space.xl,
                      maxHeight: Sizes.touchTarget + Space.xl,
                      child: MicFab(mini: true),
                    ),
                  ),
                  const SizedBox(width: Space.sm),
                  _RoundToggle(
                    tooltip: l10n.endNavigation,
                    icon: Icons.close_rounded,
                    active: false,
                    danger: true,
                    onTap: () {
                      navigation.stop();
                      context.go(AppRoutes.home);
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ).animate().slideY(
      begin: 1,
      curve: Motion.emphasized,
      duration: Motion.slow,
    );
  }
}

/// Slope and speed measured while walking (collected for better ratings).
class _LiveMeasures extends StatelessWidget {
  const _LiveMeasures({required this.state});

  final NavigationState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final slope = state.measuredSlope;
    final speed = state.speedKmh;
    final steep = slope != null && slope.abs() >= 6;
    return Row(
      children: [
        Expanded(
          child: _MeasureChip(
            icon: Icons.landscape_rounded,
            label: slope == null
                ? l10n.measuredSlopeUnknown
                : l10n.measuredSlope(slopeLabel(l10n, slope)),
            color: steep ? context.maps.warning : null,
          ),
        ),
        if (speed != null) ...[
          const SizedBox(width: Space.xs),
          _MeasureChip(
            icon: Icons.directions_walk_rounded,
            label: l10n.walkingSpeed(speedLabel(speed)),
          ),
        ],
      ],
    );
  }
}

class _MeasureChip extends StatelessWidget {
  const _MeasureChip({required this.icon, required this.label, this.color});

  final IconData icon;
  final String label;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final foreground = color ?? context.colors.onSurfaceVariant;
    return AnimatedContainer(
      duration: Motion.medium,
      padding: const EdgeInsets.symmetric(
        horizontal: Space.sm + Space.xxs,
        vertical: Space.xs + Space.xxs,
      ),
      decoration: BoxDecoration(
        color:
            color?.withValues(alpha: 0.15) ??
            context.colors.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(Radii.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: foreground),
          const SizedBox(width: Space.xs),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.text.labelLarge?.copyWith(
                color: foreground,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RoundToggle extends StatelessWidget {
  const _RoundToggle({
    required this.tooltip,
    required this.icon,
    required this.active,
    required this.onTap,
    this.danger = false,
  });

  final String tooltip;
  final IconData icon;
  final bool active;
  final bool danger;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final background = danger
        ? colors.errorContainer
        : (active ? colors.primaryContainer : colors.surfaceContainerHigh);
    final foreground = danger
        ? colors.onErrorContainer
        : (active ? colors.onPrimaryContainer : colors.onSurfaceVariant);
    return IconButton.filled(
      tooltip: tooltip,
      style: IconButton.styleFrom(
        backgroundColor: background,
        foregroundColor: foreground,
        minimumSize: const Size.square(Sizes.touchTarget),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      onPressed: onTap,
      icon: AnimatedSwitcher(
        duration: Motion.fast,
        transitionBuilder: (child, animation) =>
            ScaleTransition(scale: animation, child: child),
        child: Icon(icon, key: ValueKey(icon)),
      ),
    );
  }
}
