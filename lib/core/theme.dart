import 'package:caminhar/features/profiles/profile_model.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

/// Extra colors that are not part of [ColorScheme].
@immutable
class MapsColors extends ThemeExtension<MapsColors> {
  const MapsColors({
    required this.route,
    required this.routeCasing,
    required this.routeAlternative,
    required this.userDot,
    required this.warning,
    required this.onWarning,
    required this.warningContainer,
    required this.success,
    required this.navCard,
    required this.onNavCard,
    required this.safeNight,
    required this.accessible,
    required this.balanced,
    required this.fast,
    required this.ledText,
    required this.ledBackground,
  });

  static const day = MapsColors(
    route: Color(0xFF1A73E8),
    routeCasing: Color(0xFF1557B0),
    routeAlternative: Color(0xFF9AA0A6),
    userDot: Color(0xFF1A73E8),
    warning: Color(0xFFF9AB00),
    onWarning: Color(0xFF3C2A00),
    warningContainer: Color(0xFFFEF7E0),
    success: Color(0xFF1E8E3E),
    navCard: Color(0xFF0B8043),
    onNavCard: Color(0xFFFFFFFF),
    safeNight: Color(0xFF5B5BD6),
    accessible: Color(0xFF00897B),
    balanced: Color(0xFFE8710A),
    fast: Color(0xFF1A73E8),
    ledText: Color(0xFFFFA726),
    ledBackground: Color(0xFF111111),
  );

  static const night = MapsColors(
    route: Color(0xFF8AB4F8),
    routeCasing: Color(0xFF4A7FD4),
    routeAlternative: Color(0xFF5F6368),
    userDot: Color(0xFF8AB4F8),
    warning: Color(0xFFFDD663),
    onWarning: Color(0xFF3C2A00),
    warningContainer: Color(0xFF3A3020),
    success: Color(0xFF81C995),
    navCard: Color(0xFF0D652D),
    onNavCard: Color(0xFFFFFFFF),
    safeNight: Color(0xFFA8A8FF),
    accessible: Color(0xFF4DD0C1),
    balanced: Color(0xFFFCAD70),
    fast: Color(0xFF8AB4F8),
    ledText: Color(0xFFFFB74D),
    ledBackground: Color(0xFF0A0A0A),
  );

  final Color route;
  final Color routeCasing;
  final Color routeAlternative;
  final Color userDot;
  final Color warning;
  final Color onWarning;
  final Color warningContainer;
  final Color success;
  final Color navCard;
  final Color onNavCard;
  final Color safeNight;
  final Color accessible;
  final Color balanced;
  final Color fast;
  final Color ledText;
  final Color ledBackground;

  static const _customProfile = Color(0xFFD81B60);
  static const _greenProfile = Color(0xFF2E9D4F);

  Color profile(RouteProfileId id) => switch (id) {
    RouteProfileId.safeNight => safeNight,
    RouteProfileId.accessible => accessible,
    RouteProfileId.balanced => balanced,
    RouteProfileId.fast => fast,
    RouteProfileId.green => _greenProfile,
    RouteProfileId.custom => _customProfile,
  };

  @override
  MapsColors copyWith() => this;

  @override
  MapsColors lerp(MapsColors? other, double t) {
    if (other == null) {
      return this;
    }
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return MapsColors(
      route: mix(route, other.route),
      routeCasing: mix(routeCasing, other.routeCasing),
      routeAlternative: mix(routeAlternative, other.routeAlternative),
      userDot: mix(userDot, other.userDot),
      warning: mix(warning, other.warning),
      onWarning: mix(onWarning, other.onWarning),
      warningContainer: mix(warningContainer, other.warningContainer),
      success: mix(success, other.success),
      navCard: mix(navCard, other.navCard),
      onNavCard: mix(onNavCard, other.onNavCard),
      safeNight: mix(safeNight, other.safeNight),
      accessible: mix(accessible, other.accessible),
      balanced: mix(balanced, other.balanced),
      fast: mix(fast, other.fast),
      ledText: mix(ledText, other.ledText),
      ledBackground: mix(ledBackground, other.ledBackground),
    );
  }
}

/// Shortcuts to theme parts.
extension ThemeContext on BuildContext {
  ColorScheme get colors => Theme.of(this).colorScheme;
  TextTheme get text => Theme.of(this).textTheme;
  MapsColors get maps => Theme.of(this).extension<MapsColors>()!;
}

/// Map styles (OpenFreeMap, OSM data, no API key).
abstract final class MapStyles {
  static const day = 'https://tiles.openfreemap.org/styles/positron';
  static const night = 'https://tiles.openfreemap.org/styles/dark';
}

abstract final class AppTheme {
  static const _seed = Color(0xFF1A73E8);

  static ThemeData light() => _build(Brightness.light, MapsColors.day);

  static ThemeData dark() => _build(Brightness.dark, MapsColors.night);

  static ThemeData _build(Brightness brightness, MapsColors maps) {
    final isDark = brightness == Brightness.dark;
    final scheme =
        ColorScheme.fromSeed(
          seedColor: _seed,
          brightness: brightness,
        ).copyWith(
          primary: maps.route,
          surface: isDark ? const Color(0xFF1F1F1F) : const Color(0xFFFFFFFF),
          surfaceContainerLowest: isDark
              ? const Color(0xFF141414)
              : const Color(0xFFFFFFFF),
          surfaceContainer: isDark
              ? const Color(0xFF2A2A2A)
              : const Color(0xFFF1F3F4),
          surfaceContainerHigh: isDark
              ? const Color(0xFF303134)
              : const Color(0xFFE8EAED),
        );
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      brightness: brightness,
    );
    final textTheme = GoogleFonts.googleSansFlexTextTheme(base.textTheme)
        .apply(bodyColor: scheme.onSurface, displayColor: scheme.onSurface);
    return base.copyWith(
      textTheme: textTheme,
      extensions: [maps],
      scaffoldBackgroundColor: scheme.surface,
      chipTheme: base.chipTheme.copyWith(
        shape: const StadiumBorder(),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 56),
          shape: const StadiumBorder(),
          textStyle: textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(64, 56),
          shape: const StadiumBorder(),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surface,
        showDragHandle: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
      ),
    );
  }
}
