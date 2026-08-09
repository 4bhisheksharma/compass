enum SmoothingLevel {
  low('Low', 0.28),
  medium('Medium', 0.12),
  high('High', 0.05);

  const SmoothingLevel(this.label, this.alpha);
  final String label;
  final double alpha;
}

class CompassSettings {
  const CompassSettings({
    this.hapticEnabled = true,
    this.showCalibrationHints = true,
    this.smoothingLevel = SmoothingLevel.medium,
  });

  final bool hapticEnabled;
  final bool showCalibrationHints;
  final SmoothingLevel smoothingLevel;

  CompassSettings copyWith({
    bool? hapticEnabled,
    bool? showCalibrationHints,
    SmoothingLevel? smoothingLevel,
  }) {
    return CompassSettings(
      hapticEnabled: hapticEnabled ?? this.hapticEnabled,
      showCalibrationHints: showCalibrationHints ?? this.showCalibrationHints,
      smoothingLevel: smoothingLevel ?? this.smoothingLevel,
    );
  }
}
