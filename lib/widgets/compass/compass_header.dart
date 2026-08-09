import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../utils/compass_layout.dart';

class CompassHeader extends StatelessWidget {
  const CompassHeader({
    super.key,
    required this.directionLabel,
  });

  final String directionLabel;

  @override
  Widget build(BuildContext context) {
    return Text(
      directionLabel,
      textAlign: TextAlign.center,
      style: TextStyle(
        fontSize: CompassLayout.headerFontSize(context),
        fontWeight: FontWeight.w700,
        color: AppColors.textPrimary,
        letterSpacing: 2,
        height: 1.1,
      ),
    );
  }
}
