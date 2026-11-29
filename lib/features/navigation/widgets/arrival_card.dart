import 'package:caminhar/core/l10n.dart';
import 'package:caminhar/core/theme.dart';
import 'package:caminhar/core/tokens.dart';
import 'package:caminhar/features/navigation/navigation_providers.dart';
import 'package:caminhar/features/scenarios/scenarios_providers.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class ArrivalCard extends ConsumerWidget {
  const ArrivalCard({super.key, required this.onDone, this.summary});

  final VoidCallback onDone;
  final WalkSummary? summary;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final success = context.maps.success;
    return Material(
      color: context.colors.surface,
      elevation: 16,
      borderRadius: BorderRadius.circular(Radii.xl),
      child: Padding(
        padding: const EdgeInsets.all(Space.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
                  radius: 40,
                  backgroundColor: success,
                  child: Icon(
                    Icons.check_rounded,
                    size: 48,
                    color: context.colors.surface,
                  ),
                )
                .animate()
                .scaleXY(begin: 0, curve: Motion.bouncy, duration: Motion.slow)
                .then()
                .shake(hz: 3, duration: Motion.medium),
            const SizedBox(height: Space.md),
            Text(
              l10n.arrivedTitle,
              style: context.text.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: Space.xs),
            Text(
              l10n.arrivedBody(
                ref.watch(selectedScenarioProvider).destination.name,
              ),
              textAlign: TextAlign.center,
              style: context.text.bodyMedium,
            ),
            if (summary case final summary?) ...[
              const SizedBox(height: Space.md),
              Text(
                l10n.arrivedPace(
                  summary.takenMinutes,
                  summary.indicatedMinutes,
                ),
                textAlign: TextAlign.center,
                style: context.text.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: Space.xs),
              Text(
                l10n.arrivedPaceLearned,
                textAlign: TextAlign.center,
                style: context.text.bodyMedium,
              ),
            ],
            const SizedBox(height: Space.lg),
            FilledButton(onPressed: onDone, child: Text(l10n.done)),
          ],
        ),
      ),
    ).animate().fadeIn().scaleXY(begin: 0.8, curve: Motion.bouncy);
  }
}
