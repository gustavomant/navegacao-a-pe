import 'dart:async';

import 'package:caminhar/core/l10n.dart';
import 'package:caminhar/core/theme.dart';
import 'package:caminhar/core/tokens.dart';
import 'package:caminhar/features/integrations/integration_models.dart';
import 'package:caminhar/features/integrations/integrations_providers.dart';
import 'package:caminhar/features/location/location_providers.dart';
import 'package:caminhar/features/routes/route_model.dart';
import 'package:caminhar/features/scenarios/scenarios_data.dart';
import 'package:caminhar/features/scenarios/scenarios_providers.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Destination search through [PlaceSearch]: saved places offline, Nominatim
/// in live mode.
Future<void> showPlaceSearch(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) => const _PlaceSearchSheet(),
  );
}

class _PlaceSearchSheet extends ConsumerStatefulWidget {
  const _PlaceSearchSheet();

  @override
  ConsumerState<_PlaceSearchSheet> createState() => _PlaceSearchSheetState();
}

class _PlaceSearchSheetState extends ConsumerState<_PlaceSearchSheet> {
  Timer? _debounce;
  List<Place> _results = const [];
  bool _loading = false;
  String? _error;
  int _query = 0;

  @override
  void initState() {
    super.initState();
    unawaited(_search(''));
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final source = ref.watch(placeSearchProvider);
    final insets = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.only(bottom: insets),
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.7,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                Space.md,
                Space.md,
                Space.md,
                Space.xs,
              ),
              child: TextField(
                autofocus: isLiveData,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: l10n.searchPlacesHint,
                  prefixIcon: const Icon(Icons.search_rounded),
                  filled: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(Radii.pill),
                    borderSide: BorderSide.none,
                  ),
                ),
                onChanged: (text) {
                  _debounce?.cancel();
                  _debounce = Timer(
                    Motion.medium,
                    () => unawaited(_search(text)),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Space.lg),
              child: Text(
                isLiveData
                    ? l10n.searchSourceLive(source.name)
                    : l10n.searchSourceSaved,
                style: context.text.labelSmall?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ),
            if (_loading) const LinearProgressIndicator(),
            if (_error case final error?)
              Padding(
                padding: const EdgeInsets.all(Space.md),
                child: Text(
                  error,
                  style: TextStyle(color: context.maps.warning),
                ),
              ),
            Expanded(
              child: _results.isEmpty && !_loading
                  ? Center(child: Text(l10n.searchNoResults))
                  : ListView.builder(
                      itemCount: _results.length,
                      itemBuilder: (context, index) {
                        final place = _results[index];
                        return ListTile(
                              minTileHeight: Sizes.bigButton + Space.sm,
                              leading: const Icon(Icons.place_rounded),
                              title: Text(place.name),
                              subtitle: place.address.isEmpty
                                  ? null
                                  : Text(place.address),
                              onTap: () => unawaited(_choose(place)),
                            )
                            .animate(delay: Motion.stagger * index)
                            .fadeIn(duration: Motion.fast)
                            .slideX(begin: 0.1, curve: Motion.emphasized);
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _search(String text) async {
    final id = ++_query;
    final source = ref.read(placeSearchProvider);
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final near = ref.read(selectedScenarioProvider).origin.position;
      final results = await source.search(text, near: near);
      if (mounted && id == _query) {
        setState(() => _results = results);
      }
    } on Object {
      if (mounted && id == _query) {
        setState(() => _error = context.l10n.searchFailed(source.name));
      }
    } finally {
      if (mounted && id == _query) {
        setState(() => _loading = false);
      }
    }
  }

  /// Saved destinations open their scenario; any other place gets routes
  /// from the configured sources. Trips always start at the user's location.
  Future<void> _choose(Place place) async {
    final saved = scenarios.where(
      (s) => Geo.distance(s.destination.position, place.position) < 400,
    );
    final notifier = ref.read(selectedScenarioProvider.notifier);
    if (saved.isNotEmpty) {
      notifier.select(saved.first);
      _open(tripRouteFor(saved.first));
      return;
    }
    final origin = ref.read(userLocationProvider);
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final scenario = await ref
          .read(scenarioBuilderProvider)
          .build(origin, place);
      notifier.select(scenario);
      _open(tripRouteFor(scenario));
    } on Object {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = context.l10n.searchFailed(
            ref.read(walkRoutingProvider).name,
          );
        });
      }
    }
  }

  void _open(String path) {
    if (!mounted) {
      return;
    }
    final router = GoRouter.of(context);
    Navigator.of(context).pop();
    router.go(path);
  }
}
