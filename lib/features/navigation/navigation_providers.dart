import 'dart:async';
import 'dart:math' as math;

import 'package:caminhar/core/l10n.dart';
import 'package:caminhar/core/tokens.dart';
import 'package:caminhar/features/pace/pace_model.dart';
import 'package:caminhar/features/pace/pace_providers.dart';
import 'package:caminhar/features/profiles/profile_l10n.dart';
import 'package:caminhar/features/profiles/profile_model.dart';
import 'package:caminhar/features/profiles/profiles_providers.dart';
import 'package:caminhar/features/routes/route_l10n.dart';
import 'package:caminhar/features/routes/route_model.dart';
import 'package:caminhar/features/routes/routes_providers.dart';
import 'package:caminhar/features/scenarios/scenarios_providers.dart';
import 'package:caminhar/features/scenarios/trip_mode.dart';
import 'package:caminhar/shared/feedback/feedback_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maplibre_gl/maplibre_gl.dart';
import 'package:material_ui/material_ui.dart';

enum NavPhase { idle, running, arrived }

/// What a navigation notification is about.
enum NavNoticeKind {
  /// The route was tuned to the active profile (start and stretch by
  /// stretch).
  profile,

  /// The user left the planned path; recalculating.
  offRoute,

  /// The route changed (another route, or back to the same one).
  rerouted,
}

/// Short text notification shown on top of the map, always spoken too.
@immutable
class NavNotice {
  const NavNotice({
    required this.kind,
    required this.title,
    required this.body,
    this.icon,
  });

  final NavNoticeKind kind;
  final String title;
  final String body;
  final IconData? icon;
}

/// Demo: the next walk drifts off the route after a few seconds (deep link
/// `deviate=1` or the presenter menu).
final pendingDeviationProvider = NotifierProvider<PendingDeviation, bool>(
  PendingDeviation.new,
);

class PendingDeviation extends Notifier<bool> {
  @override
  bool build() => false;

  void set({required bool value}) => state = value;
}

/// Side of the latest turn cue, shown as an edge glow (visual twin of the
/// vibration pattern).
enum CueSide { left, right }

@immutable
class NavigationState {
  const NavigationState({
    required this.route,
    required this.cumulative,
    required this.progress,
    required this.phase,
    this.audioOn = true,
    this.hapticsOn = true,
    this.cueSide,
    this.cueSerial = 0,
    this.nextHazard = 0,
    this.alert,
    this.nextHighlight = 0,
    this.notice,
    this.noticeSerial = 0,
    this.offsetMeters = 0,
    this.offsetBearing = 0,
    this.rerouteSerial = 0,
    this.paceFactor = 1,
    this.elapsedSeconds = 0,
    this.startMeters = 0,
    this.speedKmh,
    this.summary,
  });

  final WalkRoute route;
  final List<double> cumulative;

  /// Fractional index along [WalkRoute.points].
  final double progress;
  final NavPhase phase;
  final bool audioOn;
  final bool hapticsOn;
  final CueSide? cueSide;
  final int cueSerial;

  /// Index in [WalkRoute.hazards] of the next stretch to warn about.
  final int nextHazard;

  /// Stretch being warned about, shown as a banner until the user leaves it.
  /// The walk never stops for it.
  final RouteHazard? alert;

  /// Index in [WalkRoute.highlights] of the next stretch to announce.
  final int nextHighlight;

  /// Notification on screen (profile, off route, new route).
  final NavNotice? notice;
  final int noticeSerial;

  /// Simulated walker away from the route (demo of a deviation).
  final double offsetMeters;
  final double offsetBearing;

  /// Bumped each time the route is recalculated.
  final int rerouteSerial;

  /// Personal pace when the walk started (see PersonalPace).
  final double paceFactor;

  /// Simulated walking time since [start] (the demo runs faster than real
  /// time; this is what a real walk at the simulated speed would take).
  final double elapsedSeconds;
  final double startMeters;
  final double? speedKmh;
  final WalkSummary? summary;

  /// Slope (%) measured under the walker; positive = uphill.
  double? get measuredSlope =>
      route.slopeAt(progress.floor().clamp(0, _lastIndex), cumulative);

  /// Route time adjusted to the personal pace.
  int get indicatedMinutes => math.max(1, (route.minutes * paceFactor).round());

  int get _lastIndex => route.points.length - 1;

  /// Where the walker is. On a real phone this comes from the GPS; here it
  /// is the simulated point on the route, plus [offsetMeters] when the demo
  /// makes the walker leave the path.
  LatLng get position {
    final i = progress.floor().clamp(0, _lastIndex);
    final j = math.min(i + 1, _lastIndex);
    final onRoute = Geo.lerp(route.points[i], route.points[j], progress - i);
    return offsetMeters <= 0
        ? onRoute
        : Geo.offset(onRoute, offsetBearing, offsetMeters);
  }

  double get heading {
    final i = progress.floor().clamp(0, _lastIndex - 1);
    final j = math.min(i + 3, _lastIndex);
    return Geo.bearing(route.points[i], route.points[j]);
  }

  double get traveledMeters {
    final i = progress.floor().clamp(0, _lastIndex);
    final j = math.min(i + 1, _lastIndex);
    return cumulative[i] + (cumulative[j] - cumulative[i]) * (progress - i);
  }

  double get remainingMeters => cumulative.last - traveledMeters;

  int get remainingMinutes => math.max(
    1,
    (indicatedMinutes * remainingMeters / cumulative.last).ceil(),
  );

  RouteStep get nextStep => route.steps.firstWhere(
    (step) => step.pointIndex > progress,
    orElse: () => route.steps.last,
  );

  double get metersToNextStep =>
      math.max(0, cumulative[nextStep.pointIndex] - traveledMeters);

  NavigationState copyWith({
    WalkRoute? route,
    List<double>? cumulative,
    double? progress,
    NavPhase? phase,
    bool? audioOn,
    bool? hapticsOn,
    CueSide? cueSide,
    int? cueSerial,
    int? nextHazard,
    RouteHazard? alert,
    bool clearAlert = false,
    int? nextHighlight,
    NavNotice? notice,
    bool clearNotice = false,
    int? noticeSerial,
    double? offsetMeters,
    double? offsetBearing,
    int? rerouteSerial,
    double? paceFactor,
    double? elapsedSeconds,
    double? startMeters,
    double? speedKmh,
    WalkSummary? summary,
  }) {
    return NavigationState(
      route: route ?? this.route,
      cumulative: cumulative ?? this.cumulative,
      progress: progress ?? this.progress,
      phase: phase ?? this.phase,
      audioOn: audioOn ?? this.audioOn,
      hapticsOn: hapticsOn ?? this.hapticsOn,
      cueSide: cueSide ?? this.cueSide,
      cueSerial: cueSerial ?? this.cueSerial,
      nextHazard: nextHazard ?? this.nextHazard,
      alert: clearAlert ? null : (alert ?? this.alert),
      nextHighlight: nextHighlight ?? this.nextHighlight,
      notice: clearNotice ? null : (notice ?? this.notice),
      noticeSerial: noticeSerial ?? this.noticeSerial,
      offsetMeters: offsetMeters ?? this.offsetMeters,
      offsetBearing: offsetBearing ?? this.offsetBearing,
      rerouteSerial: rerouteSerial ?? this.rerouteSerial,
      paceFactor: paceFactor ?? this.paceFactor,
      elapsedSeconds: elapsedSeconds ?? this.elapsedSeconds,
      startMeters: startMeters ?? this.startMeters,
      speedKmh: speedKmh ?? this.speedKmh,
      summary: summary ?? this.summary,
    );
  }
}

final navigationProvider =
    NotifierProvider<NavigationNotifier, NavigationState>(
      NavigationNotifier.new,
    );

/// Result of a walk: time taken vs. time indicated before starting.
@immutable
class WalkSummary {
  const WalkSummary({
    required this.takenMinutes,
    required this.indicatedMinutes,
    required this.pace,
  });

  final int takenMinutes;
  final int indicatedMinutes;
  final PersonalPace pace;
}

/// Simulates walking along the selected route with multimodal guidance.
class NavigationNotifier extends Notifier<NavigationState> {
  /// Points ahead of a hazard when the alert fires (a few dozen meters).
  static const _alertLeadPoints = 3;
  static const _minAlertTime = Duration(seconds: 8);
  DateTime _alertShownAt = DateTime(0);

  static const _noticeTime = Duration(seconds: 7);
  DateTime _noticeShownAt = DateTime(0);

  /// Off-route detection, as with a real GPS fix: warn, then recalculate.
  static const _offRouteMeters = 25.0;
  static const _rerouteMeters = 40.0;
  static const _deviationStepMeters = 7.0;

  /// Walking pace used to compare recalculated routes (m/min).
  static const _metersPerMinute = 75.0;
  bool _deviating = false;
  bool _offRouteWarned = false;
  DateTime _offRouteSince = DateTime(0);

  /// Like a real app, confirm the detour for a few seconds before
  /// recalculating (also lets the warning be heard).
  static const _confirmOffRoute = Duration(seconds: 3);
  bool _rerouted = false;
  int _deviateInTicks = -1;

  static const _pointsPerTick = 0.42;
  static const _cueDistanceMeters = 45.0;

  Timer? _timer;
  int _lastCuedStep = -1;
  int _session = 0;
  double _lastSampleMeters = 0;
  static const _sampleEveryMeters = 25.0;
  static const _minLearnMeters = 200.0;

  AppLocalizations get _l10n => lookupAppLocalizations(const Locale('pt'));

  FeedbackService get _feedback => ref.read(feedbackProvider);

  @override
  NavigationState build() {
    final route = ref.watch(selectedWalkRouteProvider);
    ref.onDispose(() => _timer?.cancel());
    return NavigationState(
      route: route,
      cumulative: Geo.cumulative(route.points),
      progress: 0,
      phase: NavPhase.idle,
      paceFactor: ref.read(effectivePaceProvider).factor,
    );
  }

  /// Starts a simulated walk and returns its session id.
  int start({bool jumpToWarning = false}) {
    _session++;
    _timer?.cancel();
    _lastCuedStep = -1;
    _deviating = false;
    _offRouteWarned = false;
    _rerouted = false;
    _deviateInTicks = -1;
    final hazards = state.route.hazards;
    // Demo shortcut (T5): start right before a stretch to warn about,
    // preferably a dangerous one.
    var target = hazards.indexWhere((h) => h.kind == HazardKind.danger);
    if (target < 0 && hazards.isNotEmpty) {
      target = 0;
    }
    final jump = jumpToWarning && target >= 0;
    final progress = jump
        ? math.max(0.0, hazards[target].startIndex - _alertLeadPoints - 1.0)
        : 0.0;
    state = NavigationState(
      route: state.route,
      cumulative: state.cumulative,
      progress: progress,
      phase: NavPhase.running,
      audioOn: state.audioOn,
      hapticsOn: state.hapticsOn,
      paceFactor: ref.read(effectivePaceProvider).factor,
      nextHazard: jump ? target : 0,
      nextHighlight: _firstHighlightAfter(state.route, progress),
    );
    state = state.copyWith(startMeters: state.traveledMeters);
    _lastSampleMeters = state.traveledMeters;
    // Says what the route was tuned for, then the first instruction.
    final profile = ref.read(activeProfileProvider);
    final name = profile.label(_l10n);
    final prefs = _preferences(profile);
    _notify(
      NavNotice(
        kind: NavNoticeKind.profile,
        title: _l10n.navProfileTitle(name),
        body: _l10n.navProfileBody(prefs),
        icon: profile.icon,
      ),
      '${_l10n.navProfileSpeech(name, prefs)} '
      '${_l10n.navStartSpeech(state.nextStep.instruction(_l10n))}',
    );
    if (ref.read(pendingDeviationProvider)) {
      ref.read(pendingDeviationProvider.notifier).set(value: false);
      _deviateInTicks = 12;
    }
    _timer = Timer.periodic(Motion.navTick, (_) => _tick());
    return _session;
  }

  /// Stops only if [session] is still the active one (a screen being
  /// disposed must not stop the walk started by the next screen).
  void stopSession(int session) {
    if (session == _session) {
      stop();
    }
  }

  void stop() {
    _timer?.cancel();
    unawaited(_feedback.stopSpeaking());
    state = state.copyWith(progress: 0, phase: NavPhase.idle);
  }

  /// Hides the hazard banner (the walk goes on either way).
  void dismissAlert() => state = state.copyWith(clearAlert: true);

  void dismissNotice() => state = state.copyWith(clearNotice: true);

  /// Demo: the walker drifts off the route (towards the closest other
  /// route) until the off-route detection recalculates. Before a walk, it
  /// waits for the next one.
  void simulateDeviation() {
    if (state.phase != NavPhase.running) {
      ref.read(pendingDeviationProvider.notifier).set(value: true);
      return;
    }
    final here = state.position;
    var bearing = (state.heading + 90) % 360;
    var closest = double.infinity;
    for (final route in ref.read(selectedScenarioProvider).routes) {
      if (route.kind == state.route.kind) {
        continue;
      }
      final (index, meters) = Geo.nearest(route.points, here);
      if (meters > 5 && meters < closest) {
        closest = meters;
        bearing = Geo.bearing(here, route.points[index]);
      }
    }
    _deviating = true;
    state = state.copyWith(offsetBearing: bearing);
  }

  /// "Prioriza ruas iluminadas, ruas movimentadas e caminhos sem escada".
  String _preferences(RouteProfile profile) {
    final items = [
      if (profile.prefersLitStreets) _l10n.prefLit,
      if (profile.prefersBusyStreets) _l10n.prefBusy,
      if (profile.prefersGreenery) _l10n.prefTrees,
      if (profile.avoidStairs) _l10n.prefNoStairs,
      if (profile.maxSlopePercent <= 6) _l10n.prefGentle,
    ];
    if (items.isEmpty) {
      return _l10n.prefShortest;
    }
    if (items.length == 1) {
      return items.single;
    }
    final head = items.sublist(0, items.length - 1).join(', ');
    return _l10n.listAnd(head, items.last);
  }

  int _firstHazardAfter(WalkRoute route, double progress) {
    final index = route.hazards.indexWhere((h) => h.startIndex > progress);
    return index < 0 ? route.hazards.length : index;
  }

  int _firstHighlightAfter(WalkRoute route, double progress) {
    final index = route.highlights.indexWhere(
      (h) => h.startIndex > progress,
    );
    return index < 0 ? route.highlights.length : index;
  }

  /// Leaves navigation and selects a route without stretches to warn about.
  /// Only on request (voice "outra rota"): hazards never interrupt.
  void showAlternative() {
    _timer?.cancel();
    _say(_l10n.navAlternativeSpeech);
    final routes = ref.read(selectedScenarioProvider).routes;
    final alternative = routes.firstWhere(
      (route) => route.hazards.isEmpty && route != state.route,
      orElse: () => routes.ofKind(RouteKind.accessible),
    );
    ref.read(selectedRouteProvider.notifier).select(alternative.kind);
  }

  void toggleAudio() {
    state = state.copyWith(audioOn: !state.audioOn);
    if (!state.audioOn) {
      unawaited(_feedback.stopSpeaking());
    }
  }

  void toggleHaptics() => state = state.copyWith(hapticsOn: !state.hapticsOn);

  void _tick() {
    if (_deviateInTicks > 0 && --_deviateInTicks == 0) {
      simulateDeviation();
    }
    final last = state.route.points.length - 1.0;
    // Off the path the walker keeps moving, away from the route.
    final next = math.min(
      last,
      state.progress + (_deviating ? _pointsPerTick / 4 : _pointsPerTick),
    );
    final before = state.traveledMeters;
    state = state.copyWith(
      progress: next,
      offsetMeters: _deviating
          ? state.offsetMeters + _deviationStepMeters
          : null,
    );
    _measure(state.traveledMeters - before);
    _expireNotice();
    if (_checkOffRoute()) {
      return;
    }

    _checkHazards(next);
    _checkHighlights(next);
    if (next >= last) {
      _timer?.cancel();
      state = state.copyWith(phase: NavPhase.arrived, summary: _learnPace());
      _buzz(HapticCue.success);
      _say(
        _l10n.navArrivedSpeech(
          ref.read(selectedScenarioProvider).destination.name,
        ),
      );
      return;
    }
    _maybeCue();
  }

  /// Simulated walker: Tobler's hiking function (slower uphill and on steep
  /// downhill) at 92 % of its flat speed. On a real phone the slope would
  /// come from the barometer + GPS and the speed from GPS.
  void _measure(double meters) {
    final slope = state.measuredSlope ?? 0;
    final speed = 6 * math.exp(-3.5 * (slope / 100 + 0.05).abs()) * 0.92;
    state = state.copyWith(
      speedKmh: speed,
      elapsedSeconds: state.elapsedSeconds + meters / (speed / 3.6),
    );
    if (state.traveledMeters - _lastSampleMeters >= _sampleEveryMeters &&
        state.measuredSlope != null) {
      _lastSampleMeters = state.traveledMeters;
      ref
          .read(slopeLogProvider.notifier)
          .add(
            SlopeSample(
              scenarioId: ref.read(selectedScenarioProvider).id,
              routeKind: state.route.kind.name,
              pointIndex: state.progress.floor(),
              slopePercent: double.parse(slope.toStringAsFixed(1)),
              speedKmh: double.parse(speed.toStringAsFixed(2)),
              at: DateTime.now(),
            ),
          );
    }
  }

  /// Compares the time taken with the router estimate for the stretch
  /// actually walked and updates the personal pace.
  WalkSummary? _learnPace() {
    final walked = state.traveledMeters - state.startMeters;
    // The personal pace is about walking: running or cycling do not change
    // it, and neither does a walk with a detour.
    if (walked < _minLearnMeters ||
        _rerouted ||
        ref.read(tripModeProvider) != TripMode.walk) {
      return null;
    }
    final share = walked / state.cumulative.last;
    final estimateSeconds = state.route.minutes * 60 * share;
    final indicated = state.indicatedMinutes * share;
    final pace = ref.read(personalPaceProvider.notifier);
    pace.learn(state.elapsedSeconds / estimateSeconds);
    return WalkSummary(
      takenMinutes: (state.elapsedSeconds / 60).round(),
      indicatedMinutes: indicated.round(),
      pace: ref.read(personalPaceProvider),
    );
  }

  void _maybeCue() {
    final step = state.nextStep;
    final index = state.route.steps.indexOf(step);
    final maneuver = step.maneuver;
    if (index == _lastCuedStep ||
        maneuver == Maneuver.arrive ||
        state.metersToNextStep > _cueDistanceMeters) {
      return;
    }
    _lastCuedStep = index;
    final side = maneuver.isLeft
        ? CueSide.left
        : (maneuver.isRight ? CueSide.right : null);
    state = state.copyWith(cueSide: side, cueSerial: state.cueSerial + 1);
    if (side != null) {
      _buzz(side == CueSide.left ? HapticCue.left : HapticCue.right);
    }
    final meters = (state.metersToNextStep / 5).round() * 5;
    _say(_l10n.navCueSpeech(meters, step.instruction(_l10n)));
  }

  /// Warns a little before each hazard and clears the banner after it.
  void _checkHazards(double progress) {
    final hazards = state.route.hazards;
    // The banner stays until the stretch is behind the user, and at least a
    // few seconds so it can be read (the demo walks faster than real life).
    if (state.alert case final alert?
        when progress > alert.endIndex &&
            DateTime.now().difference(_alertShownAt) > _minAlertTime) {
      state = state.copyWith(clearAlert: true);
    }
    if (state.nextHazard >= hazards.length) {
      return;
    }
    final hazard = hazards[state.nextHazard];
    if (progress < hazard.startIndex - _alertLeadPoints) {
      return;
    }
    state = state.copyWith(alert: hazard, nextHazard: state.nextHazard + 1);
    _alertShownAt = DateTime.now();
    _buzz(HapticCue.warning);
    _say(switch (hazard.kind) {
      HazardKind.lowLight => _l10n.navLowLightSpeech(hazard.meters),
      HazardKind.danger => _l10n.navDangerSpeech(hazard.meters),
    });
  }

  /// Distance from the walker to the route, as a real app would measure
  /// against the GPS fix. Warns first, then recalculates. Returns true when
  /// the route was replaced in this tick.
  bool _checkOffRoute() {
    final meters = Geo.distanceToLine(state.route.points, state.position);
    if (meters > _offRouteMeters && !_offRouteWarned) {
      _offRouteWarned = true;
      _offRouteSince = DateTime.now();
      _buzz(HapticCue.warning);
      _notify(
        NavNotice(
          kind: NavNoticeKind.offRoute,
          title: _l10n.navOffRouteTitle,
          body: _l10n.navOffRouteBody,
          icon: Icons.wrong_location_rounded,
        ),
        _l10n.navOffRouteSpeech,
      );
    }
    if (meters <= _rerouteMeters ||
        DateTime.now().difference(_offRouteSince) < _confirmOffRoute) {
      return false;
    }
    _reroute();
    return true;
  }

  /// Picks the best way on from where the walker is: every route of the
  /// trip is compared with the same profile weights as the list, plus the
  /// minutes still to walk. It may be another route or back to this one.
  void _reroute() {
    final here = state.position;
    final profile = ref.read(activeProfileProvider);
    final previous = state.route.kind;
    WalkRoute? best;
    var bestIndex = 0;
    var bestCost = double.infinity;
    for (final original in ref.read(selectedScenarioProvider).routes) {
      final route = original.kind == previous ? state.route : original;
      final (index, _) = Geo.nearest(route.points, here);
      final meters = Geo.distanceToLine(route.points, here);
      final cumulative = route == state.route
          ? state.cumulative
          : Geo.cumulative(route.points);
      final remaining = cumulative.last - cumulative[index] + meters;
      // scoreFor already counts the route time (-minutes): add it back and
      // use the minutes left from here instead.
      final preference = route.scoreFor(profile) + route.minutes;
      final cost = remaining / _metersPerMinute - preference;
      if (cost < bestCost) {
        best = route;
        bestIndex = index;
        bestCost = cost;
      }
    }
    final rejoined = best!.rejoinFrom(here, bestIndex + 1);
    _deviating = false;
    _offRouteWarned = false;
    _rerouted = true;
    _lastCuedStep = -1;
    state = state.copyWith(
      route: rejoined,
      cumulative: Geo.cumulative(rejoined.points),
      progress: 0,
      offsetMeters: 0,
      // Stretches already under way were announced on the old route.
      nextHazard: _firstHazardAfter(rejoined, 1),
      nextHighlight: _firstHighlightAfter(rejoined, 1),
      rerouteSerial: state.rerouteSerial + 1,
      clearAlert: true,
    );
    final street = state.nextStep.streetLabel(_l10n);
    final instruction = state.nextStep.instruction(_l10n);
    final changed = rejoined.kind != previous;
    final routeName = rejoined.kind.title(_l10n);
    _buzz(HapticCue.warning);
    _notify(
      NavNotice(
        kind: NavNoticeKind.rerouted,
        title: changed ? _l10n.navReroutedTitle : _l10n.navRejoinTitle,
        body: changed
            ? _l10n.navReroutedBody(routeName, street)
            : _l10n.navRejoinBody(street),
        icon: Icons.alt_route_rounded,
      ),
      changed
          ? _l10n.navReroutedSpeech(routeName, instruction)
          : _l10n.navRejoinSpeech(instruction),
    );
  }

  /// Announces the stretches the active profile asked for.
  void _checkHighlights(double progress) {
    final highlights = state.route.highlights;
    if (state.nextHighlight >= highlights.length) {
      return;
    }
    final highlight = highlights[state.nextHighlight];
    // Wait while an off-route or new-route notice is still being read.
    final busy =
        state.notice?.kind != null &&
        state.notice!.kind != NavNoticeKind.profile;
    if (progress < highlight.startIndex || busy) {
      return;
    }
    state = state.copyWith(nextHighlight: state.nextHighlight + 1);
    final profile = ref.read(activeProfileProvider);
    if (!highlight.mattersFor(profile)) {
      return;
    }
    final name = profile.label(_l10n);
    _notify(
      NavNotice(
        kind: NavNoticeKind.profile,
        title: highlight.kind.title(_l10n, highlight.meters),
        body: _l10n.navHighlightBody(name),
        icon: highlight.kind.icon,
      ),
      '${highlight.kind.speech(_l10n, highlight.meters)}. '
      '${_l10n.navHighlightBody(name)}',
    );
  }

  void _notify(NavNotice notice, String speech) {
    _noticeShownAt = DateTime.now();
    state = state.copyWith(
      notice: notice,
      noticeSerial: state.noticeSerial + 1,
    );
    _say(speech);
  }

  /// Notifications leave after a few seconds; "off route" stays while the
  /// walker is still away from the path.
  void _expireNotice() {
    final notice = state.notice;
    if (notice == null ||
        (notice.kind == NavNoticeKind.offRoute && _deviating) ||
        DateTime.now().difference(_noticeShownAt) < _noticeTime) {
      return;
    }
    state = state.copyWith(clearNotice: true);
  }

  void _say(String text) {
    if (state.audioOn) {
      unawaited(_feedback.speak(text));
    }
  }

  void _buzz(HapticCue cue) {
    if (state.hapticsOn) {
      unawaited(_feedback.haptic(cue));
    }
  }
}
