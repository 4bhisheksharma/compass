import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter_compass/flutter_compass.dart';

import '../models/compass_settings.dart';
import '../utils/compass_math.dart';
import 'permission_service.dart';
import 'settings_service.dart';

class CompassService extends ChangeNotifier {
  CompassService(this._settingsService) {
    _settingsService.addListener(_onSettingsChanged);
    _onSettingsChanged();
  }

  final SettingsService _settingsService;

  bool hasPermission = false;
  bool isWaiting = true;
  bool sensorUnavailable = false;
  String? errorMessage;
  double? heading;
  bool needsCalibration = false;

  final JitterDetector _jitterDetector = JitterDetector();
  HeadingSmoother _smoother = HeadingSmoother(alpha: SmoothingLevel.medium.alpha);
  StreamSubscription<CompassEvent>? _subscription;

  Future<void> initialize() async {
    await checkPermission();
  }

  Future<void> checkPermission() async {
    hasPermission = await PermissionService.isLocationGranted();
    if (hasPermission) {
      _startStream();
    } else {
      _stopStream();
    }
    notifyListeners();
  }

  void _onSettingsChanged() {
    _smoother = HeadingSmoother(
      alpha: _settingsService.settings.smoothingLevel.alpha,
      previous: _smoother.current,
    );
  }

  void _startStream() {
    _subscription?.cancel();
    isWaiting = true;
    sensorUnavailable = false;
    errorMessage = null;
    heading = null;
    _jitterDetector.reset();
    _smoother.reset();

    _subscription = FlutterCompass.events?.listen(
      _onCompassEvent,
      onError: (Object error) {
        isWaiting = false;
        errorMessage = 'Error reading heading: $error';
        notifyListeners();
      },
    );

    if (_subscription == null) {
      isWaiting = false;
      sensorUnavailable = true;
      notifyListeners();
    }
  }

  void _onCompassEvent(CompassEvent event) {
    final raw = event.heading;
    if (raw == null) {
      isWaiting = false;
      sensorUnavailable = true;
      heading = null;
      notifyListeners();
      return;
    }

    final smoothed = _smoother.smooth(raw);
    _jitterDetector.addSample(smoothed);
    needsCalibration = _jitterDetector.needsCalibration;

    isWaiting = false;
    sensorUnavailable = false;
    heading = smoothed;
    notifyListeners();
  }

  void _stopStream() {
    _subscription?.cancel();
    _subscription = null;
    _jitterDetector.reset();
    _smoother.reset();
  }

  void dismissCalibrationHint() {
    needsCalibration = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _settingsService.removeListener(_onSettingsChanged);
    _subscription?.cancel();
    super.dispose();
  }
}

/// Exponential moving average on circular headings for stable needle movement.
class HeadingSmoother {
  HeadingSmoother({required this.alpha, double? previous}) : _value = previous;

  final double alpha;
  double? _value;

  double? get current => _value;

  double smooth(double raw) {
    final normalized = (raw % 360 + 360) % 360;
    if (_value == null) {
      _value = normalized;
      return normalized;
    }

    final delta = shortestAngleDelta(_value!, normalized);
    _value = (_value! + delta * alpha) % 360;
    if (_value! < 0) _value = _value! + 360;
    return _value!;
  }

  void reset() => _value = null;
}

/// Tracks recent heading samples and detects high jitter (needs calibration).
class JitterDetector {
  JitterDetector({
    this.windowSize = 24,
    this.varianceThreshold = 60,
  });

  final int windowSize;
  final double varianceThreshold;
  final List<double> _samples = [];

  void addSample(double heading) {
    _samples.add(heading);
    if (_samples.length > windowSize) {
      _samples.removeAt(0);
    }
  }

  void reset() => _samples.clear();

  bool get needsCalibration {
    if (_samples.length < windowSize) return false;

    double sinSum = 0;
    double cosSum = 0;
    for (final h in _samples) {
      final rad = h * math.pi / 180;
      sinSum += math.sin(rad);
      cosSum += math.cos(rad);
    }
    final meanRad = math.atan2(sinSum, cosSum);
    final meanDeg = meanRad * 180 / math.pi;

    double variance = 0;
    for (final h in _samples) {
      final delta = shortestAngleDelta(meanDeg, h);
      variance += delta * delta;
    }
    variance /= _samples.length;
    return variance > varianceThreshold;
  }
}
