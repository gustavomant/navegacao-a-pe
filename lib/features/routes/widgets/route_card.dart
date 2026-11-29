import 'package:caminhar/core/l10n.dart';
import 'package:caminhar/core/theme.dart';
import 'package:caminhar/core/tokens.dart';
import 'package:caminhar/features/integrations/sourced.dart';
import 'package:caminhar/features/routes/route_l10n.dart';
import 'package:caminhar/features/routes/route_model.dart';
import 'package:caminhar/features/routes/widgets/hazard_widgets.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';

/// Route option explained in one sentence, with honest data labels. The
/// attribute list starts collapsed ("Mostrar mais") to keep the list light;
/// stretches to warn about always show as a short summary.
class RouteCard extends StatefulWidget {
  const RouteCard({
    super.key,
    required this.route,
    required this.minutes,
    required this.personalPace,
    required this.extraMinutes,
    required this.selected,
    required this.recommended,
    required this.onTap,
  });

  final WalkRoute route;
  final int extraMinutes;

  /// Route time adjusted to the user's pace.
  final int minutes;
  final bool personalPace;
  final bool selected;
  final bool recommended;
  final VoidCallback onTap;

  @override
  State<RouteCard> createState() => _RouteCardState();
}

class _RouteCardState extends State<RouteCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final RouteCard(
      :route,
      :minutes,
      :personalPace,
      :extraMinutes,
      :selected,
      :recommended,
      :onTap,
    ) = widget;
    final l10n = context.l10n;
    final colors = context.colors;
    final accent = selected ? context.maps.route : colors.onSurfaceVariant;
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
                context.maps.route.withValues(alpha: 0.10),
                colors.surface,
              )
            : colors.surfaceContainer,
        borderRadius: BorderRadius.circular(Radii.lg),
        border: Border.all(
          color: selected ? context.maps.route : Colors.transparent,
          width: 2,
        ),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(Radii.lg),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(Space.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Header(
                  route: route,
                  minutes: minutes,
                  personalPace: personalPace,
                  accent: accent,
                  recommended: recommended,
                ),
                const SizedBox(height: Space.xs),
                Text(
                  route.kind.title(l10n),
                  style: context.text.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: Space.xxs),
                Text(
                  route.kind.explanation(l10n, extraMinutes, route.mainStreet),
                  style: context.text.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                if (!_expanded && route.hazards.isNotEmpty) ...[
                  const SizedBox(height: Space.sm),
                  _HazardSummary(route: route),
                ],
                AnimatedSize(
                  duration: Motion.medium,
                  curve: Motion.emphasized,
                  alignment: Alignment.topCenter,
                  child: _expanded
                      ? _Details(route: route)
                      : const SizedBox(width: double.infinity),
                ),
                ShowMoreButton(
                  expanded: _expanded,
                  onTap: () => setState(() => _expanded = !_expanded),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Short colored tags for the stretches to warn about (collapsed card).
class _HazardSummary extends StatelessWidget {
  const _HazardSummary({required this.route});

  final WalkRoute route;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Wrap(
      spacing: Space.xs,
      runSpacing: Space.xs,
      children: [
        for (final hazard in route.hazards)
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: Space.sm,
              vertical: Space.xxs + 2,
            ),
            decoration: BoxDecoration(
              color: hazard.kind.background(context),
              borderRadius: BorderRadius.circular(Radii.pill),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  hazard.kind.icon,
                  size: 16,
                  color: hazard.kind.color(context),
                ),
                const SizedBox(width: Space.xs),
                Text(
                  hazard.kind.shortLabel(l10n),
                  style: context.text.labelMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// "Mostrar mais ▾" / "Mostrar menos ▴" for cards with a lot of detail.
class ShowMoreButton extends StatelessWidget {
  const ShowMoreButton({
    super.key,
    required this.expanded,
    required this.onTap,
  });

  final bool expanded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Align(
      alignment: Alignment.centerRight,
      child: TextButton.icon(
        style: TextButton.styleFrom(
          visualDensity: VisualDensity.compact,
          padding: const EdgeInsets.symmetric(horizontal: Space.sm),
        ),
        onPressed: onTap,
        iconAlignment: IconAlignment.end,
        icon: AnimatedRotation(
          turns: expanded ? 0.5 : 0,
          duration: Motion.medium,
          child: const Icon(Icons.keyboard_arrow_down_rounded),
        ),
        label: Text(expanded ? l10n.showLess : l10n.showMore),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.route,
    required this.minutes,
    required this.personalPace,
    required this.accent,
    required this.recommended,
  });

  final WalkRoute route;
  final int minutes;
  final bool personalPace;
  final Color accent;
  final bool recommended;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        AnimatedContainer(
          duration: Motion.medium,
          padding: const EdgeInsets.all(Space.sm),
          decoration: BoxDecoration(
            color: accent.withValues(alpha: 0.15),
            shape: BoxShape.circle,
          ),
          child: Icon(route.kind.icon, color: accent, size: 20),
        ),
        const SizedBox(width: Space.sm),
        Text(
          l10n.minutesShort(minutes),
          style: context.text.headlineSmall?.copyWith(
            fontWeight: FontWeight.w800,
            color: accent,
          ),
        ),
        if (personalPace) ...[
          const SizedBox(width: Space.xxs),
          Icon(Icons.person_rounded, size: 16, color: accent),
        ],
        const SizedBox(width: Space.sm),
        Text(
          formatDistance(l10n, route.distanceMeters.toDouble()),
          style: context.text.bodyMedium?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(width: Space.sm),
        // Long labels wrap inside the card instead of overflowing it.
        Expanded(
          child: recommended
              ? Align(
                  alignment: Alignment.centerRight,
                  child:
                      Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: Space.sm + Space.xxs,
                              vertical: Space.xs,
                            ),
                            decoration: BoxDecoration(
                              color: context.maps.success.withValues(
                                alpha: 0.16,
                              ),
                              borderRadius: BorderRadius.circular(Radii.pill),
                            ),
                            child: Text(
                              l10n.recommendedForProfile,
                              textAlign: TextAlign.center,
                              style: context.text.labelSmall?.copyWith(
                                color: context.maps.success,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          )
                          .animate()
                          .fadeIn(duration: Motion.medium)
                          .scaleXY(begin: 0.6, curve: Motion.bouncy),
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }
}

class _Details extends StatelessWidget {
  const _Details({required this.route});

  final WalkRoute route;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final chips = <(IconData, String)>[
      (Icons.lightbulb_outline_rounded, l10n.attrLit(route.litPercent)),
      if (route.treePercent > 0)
        (Icons.park_outlined, l10n.attrTrees(route.treePercent)),
      (Icons.groups_rounded, l10n.attrBusy(route.busy.label(l10n))),
      (Icons.landscape_rounded, l10n.attrSlope(route.maxSlopePercent)),
      (
        route.hasStairs ? Icons.stairs_rounded : Icons.accessible_rounded,
        route.hasStairs ? l10n.attrStairs : l10n.attrNoStairs,
      ),
    ];
    return Padding(
      padding: const EdgeInsets.only(top: Space.sm + Space.xs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (route.attributeStatus == DataStatus.missing)
            const _NoAttributesNotice()
          else
            Wrap(
              spacing: Space.xs + Space.xxs,
              runSpacing: Space.xs + Space.xxs,
              children: [
                for (final (index, (icon, label)) in chips.indexed)
                  _AttributeChip(icon: icon, label: label)
                      .animate(delay: Motion.stagger * index)
                      .fadeIn(duration: Motion.fast)
                      .slideY(begin: 0.4, curve: Motion.emphasized),
              ],
            ),
          for (final hazard in route.hazards) ...[
            const SizedBox(height: Space.xs + Space.xxs),
            HazardNotice(hazard: hazard),
          ],
        ],
      ),
    );
  }
}

class _AttributeChip extends StatelessWidget {
  const _AttributeChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: Space.sm + Space.xxs,
        vertical: Space.xs + Space.xxs,
      ),
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(Radii.pill),
        border: Border.all(color: context.colors.outlineVariant),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: context.colors.onSurfaceVariant),
          const SizedBox(width: Space.xs),
          Text(label, style: context.text.labelMedium),
        ],
      ),
    );
  }
}

/// The source had no lighting/slope data for any part of the route.
class _NoAttributesNotice extends StatelessWidget {
  const _NoAttributesNotice();

  @override
  Widget build(BuildContext context) {
    final maps = context.maps;
    return Container(
      padding: const EdgeInsets.all(Space.sm + Space.xxs),
      decoration: BoxDecoration(
        color: maps.warningContainer,
        borderRadius: BorderRadius.circular(Radii.md),
      ),
      child: Row(
        children: [
          Icon(Icons.help_outline_rounded, color: maps.warning, size: 20),
          const SizedBox(width: Space.sm),
          Expanded(
            child: Text(
              context.l10n.routeNoAttributes,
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
