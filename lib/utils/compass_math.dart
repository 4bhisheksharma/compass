/// Converts a heading in degrees (0–360) to a 16-point compass label.
String headingToCardinal(double heading) {
  const labels = [
    'N', 'NNE', 'NE', 'ENE',
    'E', 'ESE', 'SE', 'SSE',
    'S', 'SSW', 'SW', 'WSW',
    'W', 'WNW', 'NW', 'NNW',
  ];
  final index = ((heading % 360) / 22.5).round() % 16;
  return labels[index];
}

/// Full uppercase direction label for the header (8-point).
String headingToFullCardinal(double heading) {
  const labels = [
    'NORTH',
    'NORTHEAST',
    'EAST',
    'SOUTHEAST',
    'SOUTH',
    'SOUTHWEST',
    'WEST',
    'NORTHWEST',
  ];
  final index = ((heading % 360) / 45).round() % 8;
  return labels[index];
}

/// Returns the nearest cardinal direction (N=0, E=90, S=180, W=270) or null
/// if the heading is not within [threshold] degrees of a cardinal.
int? nearestCardinal(double heading, {double threshold = 3}) {
  const cardinals = [0, 90, 180, 270];
  final normalized = heading % 360;
  for (final cardinal in cardinals) {
    final delta = shortestAngleDelta(normalized, cardinal.toDouble()).abs();
    if (delta <= threshold) return cardinal;
  }
  return null;
}

/// Shortest signed angle delta from [from] to [to] in degrees (-180..180).
double shortestAngleDelta(double from, double to) {
  return ((to - from + 540) % 360) - 180;
}

/// Lerps from [current] toward [target] using shortest-path interpolation.
double lerpAngle(double current, double target, double t) {
  final delta = shortestAngleDelta(current, target);
  return (current + delta * t) % 360;
}
