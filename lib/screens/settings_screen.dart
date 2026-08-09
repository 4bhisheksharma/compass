import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../models/compass_settings.dart';
import '../../services/settings_service.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.settingsService});

  final SettingsService settingsService;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: settingsService,
      builder: (context, _) {
        final settings = settingsService.settings;
        return Scaffold(
          appBar: AppBar(
            title: const Text('Settings'),
          ),
          body: ListView(
            children: [
              const _SectionHeader(title: 'Compass'),
              SwitchListTile(
                title: const Text('Haptic feedback'),
                subtitle: const Text('Vibrate when passing N, E, S, W'),
                value: settings.hapticEnabled,
                onChanged: settingsService.setHapticEnabled,
              ),
              SwitchListTile(
                title: const Text('Calibration hints'),
                subtitle: const Text('Show tip when compass needs calibration'),
                value: settings.showCalibrationHints,
                onChanged: settingsService.setShowCalibrationHints,
              ),
              ListTile(
                title: const Text('Smoothing'),
                subtitle: Text(
                  '${settings.smoothingLevel.label} — ${_smoothingDescription(settings.smoothingLevel)}',
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: SegmentedButton<SmoothingLevel>(
                  segments: SmoothingLevel.values
                      .map(
                        (level) => ButtonSegment(
                          value: level,
                          label: Text(level.label),
                        ),
                      )
                      .toList(),
                  selected: {settings.smoothingLevel},
                  onSelectionChanged: (selection) {
                    settingsService.setSmoothingLevel(selection.first);
                  },
                ),
              ),
              const SizedBox(height: 24),
              const _SectionHeader(title: 'About'),
              const ListTile(
                title: Text('Version'),
                subtitle: Text('0.1.0'),
              ),
              ListTile(
                title: const Text('Package'),
                subtitle: Text(
                  'flutter_compass ^0.8.1',
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  String _smoothingDescription(SmoothingLevel level) {
    return switch (level) {
      SmoothingLevel.low => 'More responsive, less stable',
      SmoothingLevel.medium => 'Balanced',
      SmoothingLevel.high => 'Most stable, slightly slower',
    };
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
      child: Text(
        title.toUpperCase(),
        style: const TextStyle(
          color: AppColors.textMuted,
          fontSize: 12,
          fontWeight: FontWeight.w600,
          letterSpacing: 1.2,
        ),
      ),
    );
  }
}
