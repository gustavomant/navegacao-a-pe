import 'package:caminhar/core/l10n.dart';
import 'package:caminhar/core/theme.dart';
import 'package:caminhar/core/tokens.dart';
import 'package:caminhar/features/profiles/profile_l10n.dart';
import 'package:caminhar/features/profiles/profile_model.dart';
import 'package:caminhar/features/profiles/profiles_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Selectable profile tile used in the carousel and in the editor.
class ProfileCard extends ConsumerWidget {
  const ProfileCard({
    super.key,
    required this.profile,
    this.scheduled = false,
    this.selected,
    this.editing = false,
    this.onTap,
  });

  final RouteProfile profile;

  /// Defined by the time of day right now (automation on).
  final bool scheduled;

  /// Overrides "is the active profile" (the editor highlights its draft).
  final bool? selected;

  /// Open in the editor (may differ from the active profile).
  final bool editing;

  /// Overrides choosing the profile right away.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected =
        this.selected ?? ref.watch(activeProfileProvider).key == profile.key;
    final color = context.maps.profile(profile.id);
    final l10n = context.l10n;
    final colors = context.colors;
    return AnimatedScale(
      scale: selected ? 1 : 0.95,
      duration: Motion.medium,
      curve: Motion.bouncy,
      child: AnimatedContainer(
        duration: Motion.medium,
        curve: Motion.emphasized,
        width: 156,
        decoration: BoxDecoration(
          color: selected
              ? Color.alphaBlend(color.withValues(alpha: 0.14), colors.surface)
              : colors.surfaceContainer,
          borderRadius: BorderRadius.circular(Radii.lg),
          border: Border.all(
            color: selected || editing ? color : Colors.transparent,
            width: 2,
          ),
          boxShadow: [
            if (selected)
              BoxShadow(
                color: color.withValues(alpha: 0.3),
                blurRadius: 18,
                offset: const Offset(0, 6),
              ),
          ],
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: BorderRadius.circular(Radii.lg),
            onTap:
                onTap ??
                () => ref.read(activeProfileProvider.notifier).choose(profile),
            child: Padding(
              padding: const EdgeInsets.all(Space.md - Space.xs),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 20,
                        backgroundColor: color,
                        child: Icon(profile.icon, color: colors.surface),
                      ),
                      const Spacer(),
                      AnimatedSwitcher(
                        duration: Motion.medium,
                        transitionBuilder: (child, animation) =>
                            ScaleTransition(scale: animation, child: child),
                        child: selected
                            ? Icon(
                                Icons.check_circle_rounded,
                                key: const ValueKey('on'),
                                color: color,
                              )
                            : editing
                            ? Icon(
                                Icons.edit_rounded,
                                key: const ValueKey('edit'),
                                color: color,
                              )
                            : const SizedBox.shrink(key: ValueKey('off')),
                      ),
                    ],
                  ),
                  const SizedBox(height: Space.sm),
                  Text(
                    profile.label(l10n),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: Space.xxs),
                  Text(
                    scheduled ? l10n.scheduledNow : profile.description(l10n),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.bodySmall?.copyWith(
                      color: scheduled ? color : colors.onSurfaceVariant,
                      fontWeight: scheduled ? FontWeight.w700 : null,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
