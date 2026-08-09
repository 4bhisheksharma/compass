import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Responsive layout helpers for the compass UI.
abstract final class CompassLayout {
  static double dialSize(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final shortestSide = math.min(size.width, size.height);
    return (shortestSide * 0.78).clamp(260.0, 420.0);
  }

  static double headerFontSize(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return (width * 0.095).clamp(28.0, 44.0);
  }

  static double centerDegreeFontSize(double dialSize) {
    return (dialSize * 0.16).clamp(36.0, 56.0);
  }

  static EdgeInsets screenPadding(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return EdgeInsets.symmetric(horizontal: width * 0.06);
  }
}
