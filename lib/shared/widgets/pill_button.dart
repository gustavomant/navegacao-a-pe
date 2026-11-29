import 'package:caminhar/core/theme.dart';
import 'package:caminhar/core/tokens.dart';
import 'package:material_ui/material_ui.dart';

/// Rounded, separate option button (trip mode, theme, ...): filled when
/// selected.
class PillButton extends StatelessWidget {
  const PillButton({
    super.key,
    required this.icon,
    required this.label,
    required this.selected,
    this.onTap,
    this.dropdown = false,
  });

  final IconData icon;
  final String label;
  final bool selected;

  /// Null when the parent handles the tap (the select opens its menu).
  final VoidCallback? onTap;

  /// Shows the "opens a list" arrow.
  final bool dropdown;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final fg = selected ? colors.onPrimary : colors.onSurface;
    return AnimatedContainer(
      duration: Motion.medium,
      curve: Motion.emphasized,
      decoration: BoxDecoration(
        color: selected ? colors.primary : colors.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(Radii.pill),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          customBorder: const StadiumBorder(),
          // Without its own tap the ancestor (menu button) receives it.
          onTap: onTap == null || selected ? null : onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: Space.sm,
              vertical: Space.sm + Space.xxs,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 18, color: fg),
                const SizedBox(width: Space.xs + Space.xxs),
                Flexible(
                  // Shrinks the label a little instead of cutting it.
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      label,
                      maxLines: 1,
                      style: context.text.labelLarge?.copyWith(
                        color: fg,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                if (dropdown) ...[
                  const SizedBox(width: Space.xxs),
                  Icon(Icons.arrow_drop_down_rounded, size: 20, color: fg),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
