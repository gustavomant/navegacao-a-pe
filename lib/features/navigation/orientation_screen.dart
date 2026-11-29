import 'dart:async';
import 'dart:math' as math;

import 'package:caminhar/core/l10n.dart';
import 'package:caminhar/core/router.dart';
import 'package:caminhar/core/theme.dart';
import 'package:caminhar/core/tokens.dart';
import 'package:caminhar/features/profiles/widgets/profile_badge.dart';
import 'package:caminhar/features/routes/route_l10n.dart';
import 'package:caminhar/features/routes/route_model.dart';
import 'package:caminhar/features/routes/routes_providers.dart';
import 'package:caminhar/shared/feedback/feedback_providers.dart';
import 'package:caminhar/shared/widgets/back_to.dart';
import 'package:flutter/physics.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// T3 – Initial orientation: which way to turn before starting.
class OrientationScreen extends ConsumerStatefulWidget {
  const OrientationScreen({super.key});

  @override
  ConsumerState<OrientationScreen> createState() => _OrientationScreenState();
}

class _OrientationScreenState extends ConsumerState<OrientationScreen>
    with SingleTickerProviderStateMixin {
  static const _alignedDegrees = 12.0;

  late final AnimationController _turn = AnimationController.unbounded(
    vsync: this,
  )..addListener(_onTurn);
  Timer? _simulateTimer;
  bool _aligned = false;

  /// Simulated user heading: the user starts facing north.
  double get _heading => _targetRelative * _turn.value;

  double get _targetRelative {
    final route = ref.read(selectedWalkRouteProvider);
    final points = route.points;
    final bearing = Geo.bearing(
      points.first,
      points[math.min(4, points.length - 1)],
    );
    return ((bearing + 540) % 360) - 180;
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final l10n = context.l10n;
      unawaited(
        ref
            .read(feedbackProvider)
            .speak(l10n.orientationSpeech(_turnLabel(l10n))),
      );
    });
    _simulateTimer = Timer(const Duration(milliseconds: 2200), () {
      unawaited(
        _turn.animateWith(SpringSimulation(Motion.softSpring, 0, 1, 0)),
      );
    });
  }

  @override
  void dispose() {
    _simulateTimer?.cancel();
    _turn.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final route = ref.watch(selectedWalkRouteProvider);
    final firstStep = route.steps.first;
    final nextIndex = route.steps.length > 1 ? route.steps[1].pointIndex : 1;
    final meters = Geo.cumulative(route.points)[nextIndex];
    final colors = context.colors;
    final accent = _aligned ? context.maps.success : colors.primary;
    // Same place as the back arrow: the route list.
    return BackTo(
      target: AppRoutes.routes,
      child: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(Space.md),
            child: Column(
              children: [
                Row(
                  children: [
                    IconButton(
                      tooltip: l10n.back,
                      onPressed: () => context.go(AppRoutes.routes),
                      icon: const Icon(Icons.arrow_back_rounded),
                    ),
                    const Spacer(),
                    const ProfileBadge(compact: true),
                  ],
                ),
                const Spacer(),
                AnimatedSwitcher(
                  duration: Motion.medium,
                  transitionBuilder: (child, animation) => FadeTransition(
                    opacity: animation,
                    child: SlideTransition(
                      position: Tween(
                        begin: const Offset(0, 0.3),
                        end: Offset.zero,
                      ).animate(animation),
                      child: child,
                    ),
                  ),
                  child: Text(
                    _aligned ? l10n.orientationAligned : _turnLabel(l10n),
                    key: ValueKey(_aligned),
                    textAlign: TextAlign.center,
                    style: context.text.displaySmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: accent,
                    ),
                  ),
                ),
                const SizedBox(height: Space.sm),
                Text(
                  l10n.orientationSubtitle(
                    firstStep.streetLabel(l10n),
                    formatDistance(l10n, meters),
                  ),
                  textAlign: TextAlign.center,
                  style: context.text.titleMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: Space.xl),
                AnimatedBuilder(
                  animation: _turn,
                  builder: (context, _) => _Compass(
                    heading: _heading,
                    arrowAngle: _targetRelative - _heading,
                    color: accent,
                  ),
                ).animate().scaleXY(
                  begin: 0.7,
                  duration: Motion.slow,
                  curve: Motion.bouncy,
                ),
                const SizedBox(height: Space.md),
                Text(
                  l10n.orientationHint,
                  textAlign: TextAlign.center,
                  style: context.text.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const Spacer(),
                SizedBox(
                  width: double.infinity,
                  child: AnimatedScale(
                    scale: _aligned ? 1.04 : 1,
                    duration: Motion.medium,
                    curve: Motion.bouncy,
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: accent,
                        minimumSize: const Size.fromHeight(Sizes.bigButton + 8),
                      ),
                      onPressed: () => context.go(AppRoutes.navigate),
                      icon: const Icon(Icons.directions_walk_rounded),
                      label: Text(l10n.startNavigation),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _turnLabel(AppLocalizations l10n) {
    final relative = _targetRelative;
    if (relative < -20) {
      return l10n.turnLeftToStart;
    }
    if (relative > 20) {
      return l10n.turnRightToStart;
    }
    return l10n.goStraightToStart;
  }

  void _onTurn() {
    final aligned = (_targetRelative - _heading).abs() < _alignedDegrees;
    if (aligned != _aligned) {
      setState(() => _aligned = aligned);
      if (aligned) {
        final feedback = ref.read(feedbackProvider);
        unawaited(feedback.haptic(HapticCue.success));
        unawaited(feedback.speak(context.l10n.orientationAlignedSpeech));
      }
    }
  }
}

class _Compass extends StatelessWidget {
  const _Compass({
    required this.heading,
    required this.arrowAngle,
    required this.color,
  });

  final double heading;
  final double arrowAngle;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return SizedBox.square(
      dimension: Sizes.compass,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Transform.rotate(
            angle: -heading * math.pi / 180,
            child: CustomPaint(
              size: const Size.square(Sizes.compass),
              painter: _DialPainter(
                tick: colors.outline,
                text: colors.onSurfaceVariant,
                north: colors.error,
                textStyle: context.text.titleMedium!,
              ),
            ),
          ),
          AnimatedContainer(
            duration: Motion.medium,
            width: Sizes.compass * 0.56,
            height: Sizes.compass * 0.56,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color.withValues(alpha: 0.12),
              boxShadow: [
                BoxShadow(
                  color: color.withValues(alpha: 0.35),
                  blurRadius: 32,
                ),
              ],
            ),
          ),
          Transform.rotate(
            angle: arrowAngle * math.pi / 180,
            child: Icon(Icons.navigation_rounded, size: 96, color: color),
          ),
        ],
      ),
    );
  }
}

class _DialPainter extends CustomPainter {
  _DialPainter({
    required this.tick,
    required this.text,
    required this.north,
    required this.textStyle,
  });

  final Color tick;
  final Color text;
  final Color north;
  final TextStyle textStyle;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.width / 2;
    final paint = Paint()
      ..color = tick
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 72; i++) {
      final angle = i * 5 * math.pi / 180;
      final major = i % 18 == 0;
      final length = major ? 16.0 : (i % 2 == 0 ? 9.0 : 5.0);
      paint.strokeWidth = major ? 3 : 1.5;
      final direction = Offset(math.sin(angle), -math.cos(angle));
      canvas.drawLine(
        center + direction * (radius - 4),
        center + direction * (radius - 4 - length),
        paint,
      );
    }
    const labels = ['N', 'L', 'S', 'O'];
    for (var i = 0; i < 4; i++) {
      final angle = i * math.pi / 2;
      final painter = TextPainter(
        text: TextSpan(
          text: labels[i],
          style: textStyle.copyWith(
            color: i == 0 ? north : text,
            fontWeight: FontWeight.w800,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final direction = Offset(math.sin(angle), -math.cos(angle));
      final position = center + direction * (radius - 36);
      painter.paint(
        canvas,
        position - Offset(painter.width / 2, painter.height / 2),
      );
    }
  }

  @override
  bool shouldRepaint(_DialPainter oldDelegate) =>
      oldDelegate.tick != tick || oldDelegate.text != text;
}
