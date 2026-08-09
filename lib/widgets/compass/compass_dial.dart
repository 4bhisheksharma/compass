import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../utils/compass_layout.dart';

class CompassDial extends StatelessWidget {
  const CompassDial({
    super.key,
    required this.rotationDegrees,
    required this.heading,
    required this.dialSize,
  });

  final double rotationDegrees;
  final double heading;
  final double dialSize;

  @override
  Widget build(BuildContext context) {
    final centerFontSize = CompassLayout.centerDegreeFontSize(dialSize);

    return SizedBox(
      width: dialSize,
      height: dialSize,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Neomorphic outer shadow
          Container(
            width: dialSize,
            height: dialSize,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.dialShadow.withValues(alpha: 0.9),
                  blurRadius: 24,
                  offset: const Offset(0, 10),
                ),
                BoxShadow(
                  color: AppColors.dialHighlight.withValues(alpha: 0.08),
                  blurRadius: 12,
                  offset: const Offset(0, -4),
                ),
              ],
            ),
          ),
          Transform.rotate(
            angle: -rotationDegrees * math.pi / 180,
            child: CustomPaint(
              size: Size(dialSize, dialSize),
              painter: CompassDialPainter(dialSize: dialSize),
            ),
          ),
          // Fixed center degree readout
          Text(
            '${heading.round()}°',
            style: TextStyle(
              fontSize: centerFontSize,
              fontWeight: FontWeight.w300,
              color: AppColors.textPrimary,
              letterSpacing: 1,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

class CompassDialPainter extends CustomPainter {
  CompassDialPainter({required this.dialSize});

  final double dialSize;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    _drawOuterDisc(canvas, center, radius);
    _drawDegreeRing(canvas, center, radius);
    _drawInnerDisc(canvas, center, radius);
    _drawCardinals(canvas, center, radius);
  }

  void _drawOuterDisc(Canvas canvas, Offset center, double radius) {
    canvas.drawCircle(
      center,
      radius - 1,
      Paint()
        ..shader = RadialGradient(
          colors: [
            AppColors.dialOuter,
            AppColors.dialInner,
          ],
          stops: const [0.55, 1.0],
        ).createShader(Rect.fromCircle(center: center, radius: radius)),
    );

    canvas.drawCircle(
      center,
      radius - 2,
      Paint()
        ..color = AppColors.dialHighlight.withValues(alpha: 0.35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
  }

  void _drawDegreeRing(Canvas canvas, Offset center, double radius) {
    for (int deg = 0; deg < 360; deg += 5) {
      final rad = (deg - 90) * math.pi / 180;
      final isMajor = deg % 45 == 0;
      final tickLen = isMajor ? 12.0 : 5.0;
      final tickStart = radius - 10 - tickLen;
      final tickEnd = radius - 10;

      canvas.drawLine(
        Offset(
          center.dx + tickStart * math.cos(rad),
          center.dy + tickStart * math.sin(rad),
        ),
        Offset(
          center.dx + tickEnd * math.cos(rad),
          center.dy + tickEnd * math.sin(rad),
        ),
        Paint()
          ..color = isMajor
              ? AppColors.degreeLabel
              : AppColors.degreeLabel.withValues(alpha: 0.35)
          ..strokeWidth = isMajor ? 1.5 : 0.8
          ..strokeCap = StrokeCap.round,
      );

      if (isMajor) {
        final labelRadius = radius - 28;
        _drawLabel(
          canvas,
          '$deg',
          Offset(
            center.dx + labelRadius * math.cos(rad),
            center.dy + labelRadius * math.sin(rad),
          ),
          fontSize: dialSize * 0.038,
          color: AppColors.degreeLabel,
          weight: FontWeight.w500,
        );
      }
    }
  }

  void _drawInnerDisc(Canvas canvas, Offset center, double radius) {
    final innerRadius = radius * 0.58;
    canvas.drawCircle(
      center,
      innerRadius,
      Paint()
        ..shader = RadialGradient(
          colors: [
            AppColors.dialInner,
            AppColors.dialInner.withValues(alpha: 0.85),
          ],
        ).createShader(Rect.fromCircle(center: center, radius: innerRadius)),
    );

    canvas.drawCircle(
      center,
      innerRadius,
      Paint()
        ..color = AppColors.dialHighlight.withValues(alpha: 0.25)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
  }

  void _drawCardinals(Canvas canvas, Offset center, double radius) {
    const cardinals = {
      0: ('N', AppColors.northRed, true),
      90: ('E', AppColors.textPrimary, false),
      180: ('S', AppColors.textPrimary, false),
      270: ('W', AppColors.textPrimary, false),
    };

    final labelRadius = radius * 0.38;
    final dotRadius = radius * 0.46;

    cardinals.forEach((deg, data) {
      final (label, color, isNorth) = data;
      final rad = (deg - 90) * math.pi / 180;

      if (isNorth) {
        _drawNorthPointer(canvas, center, radius, rad);
      } else {
        canvas.drawCircle(
          Offset(
            center.dx + dotRadius * math.cos(rad),
            center.dy + dotRadius * math.sin(rad),
          ),
          dialSize * 0.012,
          Paint()..color = AppColors.goldAccent.withValues(alpha: 0.85),
        );
      }

      _drawLabel(
        canvas,
        label,
        Offset(
          center.dx + labelRadius * math.cos(rad),
          center.dy + labelRadius * math.sin(rad),
        ),
        fontSize: dialSize * (isNorth ? 0.065 : 0.055),
        color: color,
        weight: isNorth ? FontWeight.w700 : FontWeight.w600,
      );
    });
  }

  void _drawNorthPointer(Canvas canvas, Offset center, double radius, double rad) {
    final tipRadius = radius * 0.30;
    final baseRadius = radius * 0.36;
    final tip = Offset(
      center.dx + tipRadius * math.cos(rad),
      center.dy + tipRadius * math.sin(rad),
    );
    final baseLeft = Offset(
      center.dx + baseRadius * math.cos(rad + 0.12),
      center.dy + baseRadius * math.sin(rad + 0.12),
    );
    final baseRight = Offset(
      center.dx + baseRadius * math.cos(rad - 0.12),
      center.dy + baseRadius * math.sin(rad - 0.12),
    );

    canvas.drawPath(
      Path()
        ..moveTo(tip.dx, tip.dy)
        ..lineTo(baseLeft.dx, baseLeft.dy)
        ..lineTo(baseRight.dx, baseRight.dy)
        ..close(),
      Paint()..color = AppColors.northRed,
    );
  }

  void _drawLabel(
    Canvas canvas,
    String text,
    Offset position, {
    required double fontSize,
    required Color color,
    required FontWeight weight,
  }) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: fontSize,
          fontWeight: weight,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    painter.paint(
      canvas,
      position - Offset(painter.width / 2, painter.height / 2),
    );
  }

  @override
  bool shouldRepaint(covariant CompassDialPainter oldDelegate) =>
      oldDelegate.dialSize != dialSize;
}
