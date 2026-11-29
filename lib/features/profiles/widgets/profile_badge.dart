import 'dart:async';

import 'package:caminhar/core/l10n.dart';
import 'package:caminhar/core/router.dart';
import 'package:caminhar/core/theme.dart';
import 'package:caminhar/core/tokens.dart';
import 'package:caminhar/features/demo/demo_menu.dart';
import 'package:caminhar/features/profiles/profile_l10n.dart';
import 'package:caminhar/features/profiles/profiles_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Always-visible active profile (heuristic: visibility of system status).
/// Tap edits the profile; long press opens the presenter menu.
class ProfileBadge extends ConsumerWidget {
  const ProfileBadge({super.key, this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(activeProfileProvider);
    final color = context.maps.profile(profile.id);
    final l10n = context.l10n;
    return Semantics(
      button: true,
      label: l10n.activeProfileSemantics(profile.label(l10n)),
      child: Material(
        color: Color.alphaBlend(
          color.withValues(alpha: 0.16),
          context.colors.surface,
        ),
        shape: StadiumBorder(side: BorderSide(color: color, width: 1.5)),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: () => unawaited(context.push(AppRoutes.profile)),
          onLongPress: () => unawaited(showDemoMenu(context)),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: Sizes.touchTarget - 8),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: Space.md - Space.xs,
                vertical: Space.xs,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedSwitcher(
                    duration: Motion.medium,
                    transitionBuilder: (child, animation) => RotationTransition(
                      turns: Tween<double>(
                        begin: -0.25,
                        end: 0,
                      ).animate(animation),
                      child: ScaleTransition(scale: animation, child: child),
                    ),
                    child: Icon(
                      profile.icon,
                      key: ValueKey(profile.id),
                      color: color,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: Space.sm),
                  AnimatedSize(
                    duration: Motion.medium,
                    curve: Motion.emphasized,
                    child: Text(
                      compact
                          ? profile.label(l10n)
                          : l10n.profileActive(profile.label(l10n)),
                      style: context.text.labelLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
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
