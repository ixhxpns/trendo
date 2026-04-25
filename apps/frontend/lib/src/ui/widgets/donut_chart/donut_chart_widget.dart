import 'dart:math';
import 'package:flutter/material.dart';

final class DonutChartWidget extends StatelessWidget {
  const DonutChartWidget({
    super.key,
    required this.percents,
    required this.percentsColors,
    required this.size,
    this.child,
    this.strokeWidth = 8.0,
  });

  final List<double> percents;
  final List<Color> percentsColors;
  final double strokeWidth;
  final double size;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        fit: StackFit.expand,
        children: [
          CustomPaint(
            painter: _DonutChartPainter(
              percents: percents,
              percentsColors: percentsColors,
              strokeWidth: strokeWidth,
            ),
          ),
          Center(child: child),
        ],
      ),
    );
  }
}

final class _DonutChartPainter extends CustomPainter {
  _DonutChartPainter({
    required this.percents,
    required this.percentsColors,
    this.strokeWidth = 8.0,
  });

  final double strokeWidth;
  final List<double> percents;
  final List<Color> percentsColors;

  @override
  void paint(Canvas canvas, Size size) {
    const double startPoint = -pi / 2;
    for (int i = 0; i < percents.length; i++) {
      // Init painter
      final arcPaint = Paint();
      arcPaint.color = percentsColors[i];
      arcPaint.style = PaintingStyle.stroke;
      arcPaint.strokeCap = StrokeCap.round;
      arcPaint.strokeWidth = strokeWidth;
      // Calculation of the start and end points of the arc
      final double currentPercentInRadian = pi * 2 * (i > 0 ? percents.sublist(0, i).reduce((value, element) => value + element) : 0);
      final double startAngle = startPoint + currentPercentInRadian;
      final double sweepAngle = pi * 2 * percents[i];
      canvas.drawArc(
        Rect.fromCenter(center: Offset(size.width / 2, size.height / 2), width: size.width - strokeWidth, height: size.height - strokeWidth),
        startAngle,
        sweepAngle,
        false,
        arcPaint,
      );
    }

    // final fillPaint = Paint();
    // fillPaint.color = AppColors.red;
    // fillPaint.style = PaintingStyle.stroke;
    // fillPaint.strokeWidth = strokeWidth;
    // canvas.drawArc(
    //   Rect.fromCenter(center: Offset(size.width / 2, size.height / 2), width: size.width - strokeWidth, height: size.height - strokeWidth),
    //   -pi / 2,
    //   pi * 2 * percent,
    //   false,
    //   fillPaint,
    // );

    // final fillPaint2 = Paint();
    // fillPaint2.color = AppColors.violet;
    // fillPaint2.style = PaintingStyle.stroke;
    // fillPaint2.strokeWidth = strokeWidth;
    // canvas.drawArc(
    //   Rect.fromCenter(center: Offset(size.width / 2, size.height / 2), width: size.width - strokeWidth, height: size.height - strokeWidth),
    //   pi * 2 * percent - (pi / 2),
    //   pi * 2 * percent2,
    //   false,
    //   fillPaint2,
    // );
    //
    // final fillPaint3 = Paint();
    // fillPaint3.color = AppColors.green;
    // fillPaint3.style = PaintingStyle.stroke;
    // fillPaint3.strokeWidth = strokeWidth;
    // canvas.drawArc(
    //   Rect.fromCenter(center: Offset(size.width / 2, size.height / 2), width: size.width - strokeWidth, height: size.height - strokeWidth),
    //   pi * 2 * (percent2 + percent) - (pi / 2),
    //   pi * 2 * (1.0 - percent - percent2),
    //   false,
    //   fillPaint3,
    // );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return true;
  }
}
