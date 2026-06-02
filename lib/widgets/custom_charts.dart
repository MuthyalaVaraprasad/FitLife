import 'dart:math';
import 'package:flutter/material.dart';
import '../themes/app_theme.dart';

// ========================================================
// 1. TODAY'S PROGRESS CIRCLE PAINTER
// ========================================================

class TodayProgressCircle extends StatelessWidget {
  final double percentage; // value between 0.0 and 1.0
  final double size;
  final Widget? centerWidget;

  const TodayProgressCircle({
    Key? key,
    required this.percentage,
    this.size = 140,
    this.centerWidget,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: Size(size, size),
            painter: _ProgressCirclePainter(
              percentage: percentage,
              trackColor: AppTheme.isDarkMode ? Colors.white.withOpacity(0.05) : Colors.black.withOpacity(0.05),
              progressColor: AppTheme.neonPurple,
              glowColor: AppTheme.neonPink,
            ),
          ),
          centerWidget ??
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '${(percentage * 100).toInt()}%',
                    style: Theme.of(context).textTheme.displayLarge?.copyWith(
                          fontSize: size * 0.22,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                  ),
                ],
              ),
        ],
      ),
    );
  }
}

class _ProgressCirclePainter extends CustomPainter {
  final double percentage;
  final Color trackColor;
  final Color progressColor;
  final Color glowColor;

  _ProgressCirclePainter({
    required this.percentage,
    required this.trackColor,
    required this.progressColor,
    required this.glowColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = min(size.width, size.height) / 2 - 12;
    const strokeWidth = 10.0;

    // 1. Track Paint
    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    canvas.drawCircle(center, radius, trackPaint);

    // 2. Neon Glow Paint (drawn slightly wider underneath)
    if (percentage > 0) {
      final glowPaint = Paint()
        ..shader = SweepGradient(
          colors: [progressColor.withOpacity(0.1), glowColor.withOpacity(0.8)],
          stops: const [0.0, 1.0],
        ).createShader(Rect.fromCircle(center: center, radius: radius))
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = strokeWidth + 4
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -pi / 2,
        2 * pi * percentage,
        false,
        glowPaint,
      );

      // 3. Solid Progress Line
      final progressPaint = Paint()
        ..shader = SweepGradient(
          colors: [progressColor, glowColor],
          stops: const [0.0, 1.0],
          transform: const GradientRotation(-pi / 2),
        ).createShader(Rect.fromCircle(center: center, radius: radius))
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = strokeWidth;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -pi / 2,
        2 * pi * percentage,
        false,
        progressPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _ProgressCirclePainter oldDelegate) {
    return oldDelegate.percentage != percentage;
  }
}

// ========================================================
// 2. SLEEK SPARKLINE CHART (LINE GRAPH WITH GRADIENT UNDERNEATH)
// ========================================================

class SleekSparklineChart extends StatelessWidget {
  final List<double> values;
  final List<String> labels;
  final double height;
  final Color lineColor;
  final List<Color>? gradientColors;

  const SleekSparklineChart({
    Key? key,
    required this.values,
    required this.labels,
    this.height = 140,
    this.lineColor = AppTheme.neonBlue,
    this.gradientColors,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 15),
      child: CustomPaint(
        size: Size(double.infinity, height - 30),
        painter: _SparklineChartPainter(
          values: values,
          labels: labels,
          lineColor: lineColor,
          gradientColors: gradientColors ?? [lineColor.withOpacity(0.3), lineColor.withOpacity(0.01)],
        ),
      ),
    );
  }
}

class _SparklineChartPainter extends CustomPainter {
  final List<double> values;
  final List<String> labels;
  final Color lineColor;
  final List<Color> gradientColors;

  _SparklineChartPainter({
    required this.values,
    required this.labels,
    required this.lineColor,
    required this.gradientColors,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;

    final double maxVal = values.reduce(max);
    final double minVal = values.reduce(min);
    final double range = maxVal - minVal == 0 ? 1 : maxVal - minVal;

    final double widthStep = size.width / (values.length - 1);

    final List<Offset> points = [];
    for (int i = 0; i < values.length; i++) {
      final x = i * widthStep;
      // invert Y since canvas coordinates are 0 at the top
      final y = size.height - ((values[i] - minVal) / range) * (size.height - 10);
      points.add(Offset(x, y));
    }

    // 1. Draw gradient fill below line
    final fillPath = Path();
    fillPath.moveTo(0, size.height);
    for (int i = 0; i < points.length; i++) {
      fillPath.lineTo(points[i].dx, points[i].dy);
    }
    fillPath.lineTo(points.last.dx, size.height);
    fillPath.close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        colors: gradientColors,
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..style = PaintingStyle.fill;

    canvas.drawPath(fillPath, fillPaint);

    // 2. Draw active sparkline
    final linePath = Path();
    linePath.moveTo(points.first.dx, points.first.dy);
    for (int i = 1; i < points.length; i++) {
      linePath.lineTo(points[i].dx, points[i].dy);
    }

    final linePaint = Paint()
      ..color = lineColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round;

    canvas.drawPath(linePath, linePaint);

    // 3. Draw Nodes (circles on points)
    final nodeBorderPaint = Paint()
      ..color = AppTheme.darkBgPrimary
      ..style = PaintingStyle.fill;

    final nodeInnerPaint = Paint()
      ..color = lineColor
      ..style = PaintingStyle.fill;

    final glowPaint = Paint()
      ..color = lineColor.withOpacity(0.3)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4)
      ..style = PaintingStyle.fill;

    for (int i = 0; i < points.length; i++) {
      canvas.drawCircle(points[i], 8.0, glowPaint);
      canvas.drawCircle(points[i], 5.0, nodeBorderPaint);
      canvas.drawCircle(points[i], 3.0, nodeInnerPaint);
    }

    // 4. Draw label values (optional, draw max and min or standard labels)
    final textPainter = TextPainter(
      textDirection: TextDirection.ltr,
    );

    for (int i = 0; i < labels.length; i++) {
      if (i % 2 == 0 || i == labels.length - 1) { // avoid cluttering
        textPainter.text = TextSpan(
          text: labels[i],
          style: const TextStyle(color: Colors.white38, fontSize: 9, fontWeight: FontWeight.bold),
        );
        textPainter.layout();
        double labelX = points[i].dx - (textPainter.width / 2);
        // keep within bounds
        if (labelX < 0) labelX = 0;
        if (labelX + textPainter.width > size.width) labelX = size.width - textPainter.width;

        textPainter.paint(canvas, Offset(labelX, size.height + 6));
      }
    }
  }

  @override
  bool shouldRepaint(covariant _SparklineChartPainter oldDelegate) {
    return oldDelegate.values != values;
  }
}

// ========================================================
// 3. NEON BAR CHART (WEEKLY CYLINDERS)
// ========================================================

class NeonBarChart extends StatelessWidget {
  final List<double> values;
  final List<String> labels;
  final double height;
  final Gradient barGradient;

  const NeonBarChart({
    Key? key,
    required this.values,
    required this.labels,
    this.height = 160,
    this.barGradient = AppTheme.purpleGradient,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      child: CustomPaint(
        size: Size(double.infinity, height - 25),
        painter: _BarChartPainter(
          values: values,
          labels: labels,
          barGradient: barGradient,
        ),
      ),
    );
  }
}

class _BarChartPainter extends CustomPainter {
  final List<double> values;
  final List<String> labels;
  final Gradient barGradient;

  _BarChartPainter({
    required this.values,
    required this.labels,
    required this.barGradient,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;

    final double maxVal = values.reduce(max);
    final double range = maxVal == 0 ? 1 : maxVal;

    final int numBars = values.length;
    final double barWidth = min(size.width / (numBars * 1.8), 16.0);
    final double spacing = (size.width - (numBars * barWidth)) / (numBars + 1);

    final textPainter = TextPainter(
      textDirection: TextDirection.ltr,
    );

    for (int i = 0; i < numBars; i++) {
      final double x = spacing + i * (barWidth + spacing);
      final double barHeight = (values[i] / range) * (size.height - 20);
      final double y = size.height - barHeight - 10;

      final rect = RRect.fromRectAndRadius(
        Rect.fromLTWH(x, y, barWidth, barHeight),
        Radius.circular(barWidth / 2),
      );

      // Draw background track
      final trackPaint = Paint()
        ..color = AppTheme.isDarkMode ? Colors.white.withOpacity(0.03) : Colors.black.withOpacity(0.03)
        ..style = PaintingStyle.fill;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, 10, barWidth, size.height - 20),
          Radius.circular(barWidth / 2),
        ),
        trackPaint,
      );

      // Draw glowing shadow under active bar
      if (barHeight > 0) {
        final shadowPaint = Paint()
          ..shader = barGradient.createShader(Rect.fromLTWH(x, y, barWidth, barHeight))
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4)
          ..style = PaintingStyle.fill;
        canvas.drawRRect(rect, shadowPaint);

        // Draw solid active bar
        final barPaint = Paint()
          ..shader = barGradient.createShader(Rect.fromLTWH(x, y, barWidth, barHeight))
          ..style = PaintingStyle.fill;
        canvas.drawRRect(rect, barPaint);
      }

      // Draw weekday label
      if (i < labels.length) {
        textPainter.text = TextSpan(
          text: labels[i],
          style: const TextStyle(color: Colors.white38, fontSize: 10, fontWeight: FontWeight.w600),
        );
        textPainter.layout();
        final labelX = x + (barWidth / 2) - (textPainter.width / 2);
        textPainter.paint(canvas, Offset(labelX, size.height + 2));
      }
    }
  }

  @override
  bool shouldRepaint(covariant _BarChartPainter oldDelegate) {
    return oldDelegate.values != values;
  }
}
