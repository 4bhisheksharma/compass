import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../services/compass_service.dart';
import '../services/settings_service.dart';
import '../theme/app_colors.dart';
import '../utils/compass_math.dart';
import '../widgets/calibration_hint.dart';
import '../widgets/compass/compass_view.dart';
import '../widgets/permission_request_view.dart';
import 'settings_screen.dart';

class CompassScreen extends StatefulWidget {
  const CompassScreen({
    super.key,
    required this.compassService,
    required this.settingsService,
  });

  final CompassService compassService;
  final SettingsService settingsService;

  @override
  State<CompassScreen> createState() => _CompassScreenState();
}

class _CompassScreenState extends State<CompassScreen>
    with SingleTickerProviderStateMixin {
  int? _lastHapticCardinal;

  late AnimationController _rotationController;
  late Animation<double> _rotationAnimation;
  double _currentRotation = 0;
  double? _lastAnimatedHeading;

  @override
  void initState() {
    super.initState();
    _rotationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );
    _rotationAnimation = AlwaysStoppedAnimation(_currentRotation);
    _rotationController.addListener(() {
      setState(() => _currentRotation = _rotationAnimation.value);
    });

    widget.compassService.addListener(_onCompassUpdate);
    widget.compassService.initialize();
  }

  @override
  void dispose() {
    widget.compassService.removeListener(_onCompassUpdate);
    _rotationController.dispose();
    super.dispose();
  }

  void _onCompassUpdate() {
    final heading = widget.compassService.heading;
    if (heading == null) return;

    if (_lastAnimatedHeading != heading) {
      _animateToHeading(heading);
      _lastAnimatedHeading = heading;
    }

    if (widget.settingsService.settings.hapticEnabled) {
      _checkHaptic(heading);
    }

    setState(() {});
  }

  void _animateToHeading(double target) {
    final begin = _currentRotation;
    final end = begin + shortestAngleDelta(begin, target);
    _rotationAnimation = Tween<double>(begin: begin, end: end).animate(
      CurvedAnimation(parent: _rotationController, curve: Curves.easeOutCubic),
    );
    _rotationController.forward(from: 0);
  }

  void _checkHaptic(double heading) {
    final cardinal = nearestCardinal(heading);
    if (cardinal != null && cardinal != _lastHapticCardinal) {
      _lastHapticCardinal = cardinal;
      HapticFeedback.mediumImpact();
    } else if (cardinal == null) {
      _lastHapticCardinal = null;
    }
  }

  void _openSettings() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SettingsScreen(settingsService: widget.settingsService),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.compassService,
      builder: (context, _) {
        final service = widget.compassService;

        return Scaffold(
          body: Container(
            decoration: const BoxDecoration(
              gradient: RadialGradient(
                center: Alignment(0, -0.25),
                radius: 1.3,
                colors: [AppColors.background, AppColors.backgroundGradientEnd],
              ),
            ),
            child: SafeArea(
              child: service.hasPermission
                  ? _buildCompassBody(service)
                  : PermissionRequestView(
                      onPermissionChanged: service.checkPermission,
                    ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildCompassBody(CompassService service) {
    if (service.isWaiting) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.goldAccent),
      );
    }

    if (service.errorMessage != null) {
      return _buildError(service.errorMessage!);
    }

    if (service.sensorUnavailable || service.heading == null) {
      return _buildError('Compass sensor unavailable');
    }

    return Stack(
      children: [
        CompassView(
          heading: service.heading!,
          rotationDegrees: _currentRotation,
          onSettingsTap: _openSettings,
        ),
        if (widget.settingsService.settings.showCalibrationHints &&
            service.needsCalibration)
          Positioned(
            left: 0,
            right: 0,
            bottom: 72,
            child: CalibrationHint(
              onDismiss: service.dismissCalibrationHint,
            ),
          ),
      ],
    );
  }

  Widget _buildError(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.sensors_off_outlined,
              size: 64,
              color: AppColors.goldAccent.withValues(alpha: 0.6),
            ),
            const SizedBox(height: 20),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 16,
                color: AppColors.textSecondary,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
