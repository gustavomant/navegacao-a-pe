import 'dart:async';

import 'package:caminhar/core/l10n.dart';
import 'package:caminhar/core/router.dart';
import 'package:caminhar/core/theme.dart';
import 'package:caminhar/core/tokens.dart';
import 'package:caminhar/features/demo/demo_menu.dart';
import 'package:caminhar/features/profiles/profiles_providers.dart';
import 'package:caminhar/features/profiles/widgets/profile_card.dart';
import 'package:caminhar/features/routes/route_l10n.dart';
import 'package:caminhar/features/scenarios/scenarios_data.dart';
import 'package:caminhar/features/scenarios/scenarios_providers.dart';
import 'package:caminhar/features/scenarios/widgets/place_search_sheet.dart';
import 'package:caminhar/features/voice/widgets/mic_fab.dart';
import 'package:caminhar/shared/widgets/map_view.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// T1 – Home: current location, destination search and the active profile
/// (defined by the time of day when automation is on).
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // The map follows the theme on screen (system setting by default).
    final dark = Theme.of(context).brightness == Brightness.dark;
    final start = ref.watch(selectedScenarioProvider).origin.position;
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: MapView(
              dark: dark,
              camera: MapCamera.follow(
                target: start,
                zoom: MapZoom.overview + 1.4,
                tilt: 0,
              ),
              userPosition: start,
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: Space.md),
              child: Column(
                children: [
                  const SizedBox(height: Space.sm),
                  // Header: where you are + settings. Search lives at the
                  // bottom, within thumb reach for one-handed use.
                  Row(
                        children: [
                          const Expanded(
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: _LocationChip(),
                            ),
                          ),
                          const SizedBox(width: Space.sm),
                          IconButton.filledTonal(
                            tooltip: context.l10n.profileSettings,
                            style: IconButton.styleFrom(
                              minimumSize: const Size.square(Sizes.bigButton),
                            ),
                            onPressed: () =>
                                unawaited(context.push(AppRoutes.profile)),
                            icon: const Icon(Icons.tune_rounded),
                          ),
                        ],
                      )
                      .animate()
                      .fadeIn(duration: Motion.medium)
                      .slideY(begin: -0.4, curve: Motion.emphasized),
                ],
              ),
            ),
          ),
          const _BottomSheet(),
        ],
      ),
    );
  }
}

class _SearchBar extends StatelessWidget {
  const _SearchBar();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    return Material(
      color: colors.surfaceContainerHigh,
      shape: const StadiumBorder(),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: () => unawaited(showPlaceSearch(context)),
        onLongPress: () => unawaited(showDemoMenu(context)),
        child: SizedBox(
          height: Sizes.bigButton,
          child: Row(
            children: [
              const SizedBox(width: Space.sm + Space.xs),
              Icon(Icons.search_rounded, color: colors.onSurfaceVariant),
              const SizedBox(width: Space.sm),
              Expanded(
                child: Text(
                  l10n.searchHint,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.bodyLarge?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ),
              const MicFab(mini: true),
            ],
          ),
        ),
      ),
    );
  }
}

/// Where the user is now (the trip origin), always visible on the map.
class _LocationChip extends ConsumerWidget {
  const _LocationChip();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final origin = ref.watch(selectedScenarioProvider).origin;
    return Material(
      color: colors.surfaceContainerHigh,
      shape: const StadiumBorder(),
      elevation: 2,
      shadowColor: Colors.black26,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          Space.sm + Space.xs,
          Space.sm,
          Space.md,
          Space.sm,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.my_location_rounded, size: 20, color: colors.primary),
            const SizedBox(width: Space.sm),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    context.l10n.youAreHere,
                    style: context.text.labelSmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  Text(
                    origin.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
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

/// Profile cards. The active one is always first: picking a card moves it to
/// the front and scrolls back to the start, and so does coming back here.
class _ProfileCarousel extends ConsumerStatefulWidget {
  const _ProfileCarousel();

  @override
  ConsumerState<_ProfileCarousel> createState() => _ProfileCarouselState();
}

class _ProfileCarouselState extends ConsumerState<_ProfileCarousel> {
  final _scroll = ScrollController();
  late final GoRouter _router = ref.read(routerProvider);
  late String _firstKey = ref.read(activeProfileProvider).key;
  String? _lastPath;

  @override
  void initState() {
    super.initState();
    _router.routerDelegate.addListener(_onRouteChanged);
  }

  @override
  void dispose() {
    _router.routerDelegate.removeListener(_onRouteChanged);
    _scroll.dispose();
    super.dispose();
  }

  void _onRouteChanged() {
    final path = _router.routerDelegate.currentConfiguration.uri.path;
    final back = path == AppRoutes.home && _lastPath != AppRoutes.home;
    _lastPath = path;
    if (!back || !mounted) {
      return;
    }
    setState(() => _firstKey = ref.read(activeProfileProvider).key);
    if (_scroll.hasClients) {
      _scroll.jumpTo(0);
    }
  }

  @override
  Widget build(BuildContext context) {
    // On the home screen the active profile always moves to the front and
    // the list scrolls back to the start (a tap, a new period, startup).
    ref.listen(activeProfileProvider.select((p) => p.key), (_, key) {
      setState(() => _firstKey = key);
      if (_scroll.hasClients) {
        unawaited(
          _scroll.animateTo(
            0,
            duration: Motion.medium,
            curve: Motion.emphasized,
          ),
        );
      }
    });
    final scheduled = ref.watch(scheduledProfileProvider);
    final auto = ref.watch(autoProfileProvider);
    final options = selectedFirst(
      ref.watch(profileOptionsProvider),
      _firstKey,
    );
    return SizedBox(
      height: 150,
      child: ListView.separated(
        controller: _scroll,
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: Space.md),
        itemCount: options.length,
        separatorBuilder: (_, _) => const SizedBox(width: Space.sm),
        itemBuilder: (context, index) {
          final profile = options[index];
          return ProfileCard(
                profile: profile,
                scheduled: auto && profile.key == scheduled.key,
              )
              .animate(delay: Motion.stagger * index + Motion.medium)
              .fadeIn()
              .slideX(begin: 0.3, curve: Motion.emphasized);
        },
      ),
    );
  }
}

class _BottomSheet extends ConsumerWidget {
  const _BottomSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final current = ref.watch(selectedScenarioProvider);
    final colors = context.colors;
    return DraggableScrollableSheet(
      initialChildSize: 0.45,
      minChildSize: 0.16,
      maxChildSize: 0.85,
      snap: true,
      snapSizes: const [0.16, 0.45, 0.85],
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
            bottom: MediaQuery.paddingOf(context).bottom + Space.md,
          ),
          children: [
            const _Handle(),
            const Padding(
              padding: EdgeInsets.fromLTRB(Space.md, 0, Space.md, Space.md),
              child: _SearchBar(),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Space.md),
              child: Text(
                l10n.profilesTitle,
                style: context.text.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(height: Space.sm),
            const _ProfileCarousel(),
            const SizedBox(height: Space.md),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Space.md),
              child: Text(
                l10n.recentTitle,
                style: context.text.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            for (final scenario in scenarios)
              _RecentTile(
                icon: scenario.icon,
                title: scenario.destination.name,
                subtitle: l10n.scenarioSubtitle(
                  scenario.area,
                  formatDistance(l10n, scenario.shortestMeters.toDouble()),
                ),
                selected: scenario.id == current.id,
                onTap: () {
                  ref.read(selectedScenarioProvider.notifier).select(scenario);
                  context.go(tripRouteFor(scenario));
                },
              ),
          ],
        ),
      ),
    );
  }
}

class _Handle extends StatelessWidget {
  const _Handle();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: Space.md - Space.xs),
        width: Space.xl,
        height: Space.xs,
        decoration: BoxDecoration(
          color: context.colors.outlineVariant,
          borderRadius: BorderRadius.circular(Radii.pill),
        ),
      ),
    );
  }
}

class _RecentTile extends StatelessWidget {
  const _RecentTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      minTileHeight: Sizes.bigButton + Space.sm,
      leading: CircleAvatar(
        backgroundColor: selected
            ? context.colors.primaryContainer
            : context.colors.surfaceContainerHigh,
        child: Icon(
          icon,
          color: selected
              ? context.colors.onPrimaryContainer
              : context.colors.onSurfaceVariant,
        ),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.north_west_rounded),
      onTap: onTap,
    );
  }
}
