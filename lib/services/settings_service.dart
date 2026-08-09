import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/compass_settings.dart';

class SettingsService extends ChangeNotifier {
  SettingsService(this._prefs);

  final SharedPreferences _prefs;
  CompassSettings _settings = const CompassSettings();

  static const _hapticKey = 'haptic_enabled';
  static const _calibrationKey = 'calibration_hints';
  static const _smoothingKey = 'smoothing_level';

  CompassSettings get settings => _settings;

  static Future<SettingsService> create() async {
    final prefs = await SharedPreferences.getInstance();
    final service = SettingsService(prefs);
    await service.load();
    return service;
  }

  Future<void> load() async {
    _settings = CompassSettings(
      hapticEnabled: _prefs.getBool(_hapticKey) ?? true,
      showCalibrationHints: _prefs.getBool(_calibrationKey) ?? true,
      smoothingLevel: SmoothingLevel.values[
          (_prefs.getInt(_smoothingKey) ?? SmoothingLevel.medium.index)
              .clamp(0, SmoothingLevel.values.length - 1)],
    );
    notifyListeners();
  }

  Future<void> setHapticEnabled(bool value) async {
    _settings = _settings.copyWith(hapticEnabled: value);
    await _prefs.setBool(_hapticKey, value);
    notifyListeners();
  }

  Future<void> setShowCalibrationHints(bool value) async {
    _settings = _settings.copyWith(showCalibrationHints: value);
    await _prefs.setBool(_calibrationKey, value);
    notifyListeners();
  }

  Future<void> setSmoothingLevel(SmoothingLevel level) async {
    _settings = _settings.copyWith(smoothingLevel: level);
    await _prefs.setInt(_smoothingKey, level.index);
    notifyListeners();
  }
}
