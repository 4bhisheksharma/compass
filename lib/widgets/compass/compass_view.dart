import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../utils/compass_layout.dart';
import '../../utils/compass_math.dart';
import 'compass_dial.dart';
import 'compass_header.dart';
import 'fixed_heading_marker.dart';

class CompassView extends StatelessWidget {
  const CompassView({
    super.key,
    required this.heading,
    required this.rotationDegrees,
    required this.onSettingsTap,
  });

  final double heading;
  final double rotationDegrees;
  final VoidCallback onSettingsTap;

  @override
  Widget build(BuildContext context) {
    final dialSize = CompassLayout.dialSize(context);
    final padding = CompassLayout.screenPadding(context);

    return Padding(
      padding: padding,
      child: Column(
        children: [
          SizedBox(height: MediaQuery.sizeOf(context).height * 0.04),
          CompassHeader(directionLabel: headingToFullCardinal(heading)),
          SizedBox(height: dialSize * 0.04),
          const FixedHeadingMarker(size: 12),
          SizedBox(height: dialSize * 0.03),
          Expanded(
            child: Center(
              child: CompassDial(
                rotationDegrees: rotationDegrees,
                heading: heading,
                dialSize: dialSize,
              ),
            ),
          ),
          IconButton(
            onPressed: onSettingsTap,
            icon: const Icon(Icons.settings_outlined),
            iconSize: 28,
            color: AppColors.textMuted,
            tooltip: 'Settings',
          ),
          SizedBox(height: MediaQuery.paddingOf(context).bottom + 8),
        ],
      ),
    );
  }
}
