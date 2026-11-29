import 'package:flutter/widgets.dart';

/// Spacing scale (4 pt grid).
abstract final class Space {
  static const double xxs = 2;
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;
}

/// Corner radii.
abstract final class Radii {
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double pill = 999;
}

/// Sizes that must stay accessible (WCAG 2.2 target size >= 48 dp).
abstract final class Sizes {
  static const double touchTarget = 48;
  static const double bigButton = 56;
  static const double fab = 64;
  static const double maneuverIcon = 56;
  static const double compass = 260;
  static const double busPhotoHeight = 176;
}

/// Motion durations, curves and springs.
abstract final class Motion {
  static const Duration instant = Duration(milliseconds: 90);
  static const Duration fast = Duration(milliseconds: 180);
  static const Duration medium = Duration(milliseconds: 320);
  static const Duration slow = Duration(milliseconds: 600);
  static const Duration routeDraw = Duration(milliseconds: 900);
  static const Duration stagger = Duration(milliseconds: 70);
  static const Duration page = Duration(milliseconds: 420);
  static const Duration navTick = Duration(milliseconds: 140);

  /// Material 3 "emphasized decelerate".
  static const Curve emphasized = Cubic(0.05, 0.7, 0.1, 1);
  static const Curve standard = Cubic(0.2, 0, 0, 1);
  static const Curve bouncy = Curves.easeOutBack;

  static final SpringDescription spring = SpringDescription.withDampingRatio(
    mass: 1,
    stiffness: 260,
    ratio: 0.62,
  );
  static final SpringDescription softSpring =
      SpringDescription.withDampingRatio(mass: 1, stiffness: 120, ratio: 0.8);
}

/// Map camera presets.
abstract final class MapZoom {
  static const double overview = 14.6;
  static const double navigation = 17.6;
  static const double navigationTilt = 55;
}
