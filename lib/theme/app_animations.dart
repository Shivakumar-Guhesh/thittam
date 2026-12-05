import 'package:flutter/animation.dart';

class AppAnimations {
  // --- Durations ---
  static const Duration durationFast = Duration(milliseconds: 150);
  static const Duration durationMedium = Duration(milliseconds: 200);
  static const Duration durationSlow = Duration(milliseconds: 300);
  static const Duration durationToast = Duration(milliseconds: 2800);

  // --- Curves ---
  static const Curve curveMain = Curves.easeOutCubic;
  static const Curve curveDrawer = Curves.easeOut;
  static const Curve curveFastOutSlowIn = Curves.fastOutSlowIn;
}
