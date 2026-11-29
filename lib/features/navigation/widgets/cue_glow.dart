import 'package:caminhar/core/theme.dart';
import 'package:caminhar/core/tokens.dart';
import 'package:caminhar/features/navigation/navigation_providers.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';

/// Pulsing light on the screen edge of the turn side: the visual twin of the
/// left/right vibration patterns (redundant feedback for deaf users).
class CueGlow extends StatelessWidget {
  const CueGlow({super.key, required this.side});

  final CueSide side;

  @override
  Widget build(BuildContext context) {
    final isLeft = side == CueSide.left;
    final color = context.maps.route;
    return Positioned(
      top: 0,
      bottom: 0,
      left: isLeft ? 0 : null,
      right: isLeft ? null : 0,
      width: Space.xxl * 2,
      child:
          IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: isLeft
                          ? Alignment.centerLeft
                          : Alignment.centerRight,
                      end: isLeft
                          ? Alignment.centerRight
                          : Alignment.centerLeft,
                      colors: [
                        color.withValues(alpha: 0.75),
                        color.withValues(alpha: 0),
                      ],
                    ),
                  ),
                  child: Center(
                    child: Icon(
                      isLeft
                          ? Icons.chevron_left_rounded
                          : Icons.chevron_right_rounded,
                      size: Space.xxl * 1.5,
                      color: Colors.white,
                    ),
                  ),
                ),
              )
              .animate()
              .fadeIn(duration: Motion.fast)
              .then()
              .fadeOut(duration: Motion.medium)
              .then()
              .fadeIn(duration: Motion.fast)
              .then()
              .fadeOut(duration: Motion.slow),
    );
  }
}
