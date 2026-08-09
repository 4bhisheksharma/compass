import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';

class FixedHeadingMarker extends StatelessWidget {
  const FixedHeadingMarker({super.key, this.size = 14});

  final double size;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(size * 2, size * 1.4),
      painter: _MarkerPainter(),
    );
  }
}

class _MarkerPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(size.width / 2, size.height)
      ..lineTo(0, 0)
      ..lineTo(size.width, 0)
      ..close();

    canvas.drawPath(path, Paint()..color = AppColors.northRed);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
