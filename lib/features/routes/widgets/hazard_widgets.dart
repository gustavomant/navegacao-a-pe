import 'package:caminhar/core/l10n.dart';
import 'package:caminhar/core/theme.dart';
import 'package:caminhar/core/tokens.dart';
import 'package:caminhar/features/routes/route_model.dart';
import 'package:caminhar/shared/widgets/map_view.dart';
import 'package:material_ui/material_ui.dart';

extension HazardPresentation on HazardKind {
  IconData get icon => switch (this) {
    HazardKind.lowLight => Icons.lightbulb_outline_rounded,
    HazardKind.danger => Icons.report_rounded,
  };

  String label(AppLocalizations l10n, int meters) => switch (this) {
    HazardKind.lowLight => l10n.hazardLowLight(meters),
    HazardKind.danger => l10n.hazardDanger(meters),
  };

  String shortLabel(AppLocalizations l10n) => switch (this) {
    HazardKind.lowLight => l10n.hazardLowLightShort,
    HazardKind.danger => l10n.hazardDangerShort,
  };

  Color color(BuildContext context) => switch (this) {
    HazardKind.lowLight => context.maps.warning,
    HazardKind.danger => context.colors.error,
  };

  Color background(BuildContext context) => switch (this) {
    HazardKind.lowLight => context.maps.warningContainer,
    HazardKind.danger => context.colors.errorContainer,
  };
}

/// Map marking over the hazards of [route]. Poorly lit: amber dashes.
/// Dangerous: red dots with round warning markers at its start, middle and
/// end, so the two read differently at a glance.
List<MapLine> hazardLines(BuildContext context, WalkRoute route, String id) => [
  for (final (index, hazard) in route.hazards.indexed)
    if (route.points.sublist(hazard.startIndex, hazard.endIndex + 1)
        case final points)
      switch (hazard.kind) {
        HazardKind.lowLight => MapLine(
          id: '$id-hazard-$index',
          points: points,
          color: hazard.kind.color(context),
          width: 9,
          dashed: true,
        ),
        HazardKind.danger => MapLine(
          id: '$id-hazard-$index',
          points: points,
          color: hazard.kind.color(context),
          width: 9,
          dotted: true,
          markers: [points.first, points[points.length ~/ 2], points.last],
        ),
      },
];

/// One line per hazard on the route card.
class HazardNotice extends StatelessWidget {
  const HazardNotice({super.key, required this.hazard});

  final RouteHazard hazard;

  @override
  Widget build(BuildContext context) {
    final kind = hazard.kind;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: Space.sm + Space.xxs,
        vertical: Space.xs + Space.xxs,
      ),
      decoration: BoxDecoration(
        color: kind.background(context),
        borderRadius: BorderRadius.circular(Radii.md),
      ),
      child: Row(
        children: [
          Icon(kind.icon, color: kind.color(context), size: 20),
          const SizedBox(width: Space.sm),
          Expanded(
            child: Text(
              kind.label(context.l10n, hazard.meters),
              style: context.text.bodySmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Banner while walking: a heads-up only, the route goes on.
class HazardBanner extends StatelessWidget {
  const HazardBanner({super.key, required this.hazard, required this.onClose});

  final RouteHazard hazard;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final kind = hazard.kind;
    final l10n = context.l10n;
    return Material(
      color: kind.background(context),
      elevation: 6,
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
            Icon(kind.icon, color: kind.color(context), size: 28),
            const SizedBox(width: Space.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    kind.label(l10n, hazard.meters),
                    style: context.text.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(l10n.hazardKeepGoing, style: context.text.bodySmall),
                ],
              ),
            ),
            IconButton(
              tooltip: l10n.close,
              onPressed: onClose,
              icon: const Icon(Icons.close_rounded),
            ),
          ],
        ),
      ),
    );
  }
}
