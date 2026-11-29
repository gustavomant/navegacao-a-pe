import 'package:caminhar/core/l10n.dart';
import 'package:caminhar/core/tokens.dart';
import 'package:caminhar/features/settings/settings_providers.dart';
import 'package:caminhar/shared/widgets/pill_button.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// System / light / dark, as separate rounded buttons (same style as the
/// trip mode buttons).
class ThemeSelector extends ConsumerWidget {
  const ThemeSelector({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final current = ref.watch(themePreferenceProvider);
    final options = [
      (ThemePreference.system, Icons.brightness_auto_rounded, l10n.themeSystem),
      (ThemePreference.light, Icons.light_mode_rounded, l10n.themeLight),
      (ThemePreference.dark, Icons.dark_mode_rounded, l10n.themeDark),
    ];
    return Row(
      children: [
        for (final (index, (value, icon, label)) in options.indexed) ...[
          if (index > 0) const SizedBox(width: Space.sm),
          Expanded(
            child: PillButton(
              icon: icon,
              label: label,
              selected: value == current,
              onTap: () =>
                  ref.read(themePreferenceProvider.notifier).set(value),
            ),
          ),
        ],
      ],
    );
  }
}
