import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../utils/formatters.dart';

class CalorieArcGauge extends StatelessWidget {
  final int eatenCalories;
  final int targetCalories;
  final int burnedCalories;

  const CalorieArcGauge({
    super.key,
    required this.eatenCalories,
    required this.targetCalories,
    this.burnedCalories = 0,
  });

  int get remainingCalories {
    final rem = targetCalories - eatenCalories + burnedCalories;
    return rem < 0 ? 0 : rem;
  }

  double get progress {
    if (targetCalories == 0) return 0.0;
    final val = (eatenCalories - burnedCalories) / targetCalories;
    return val.clamp(0.0, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Left: Eaten Calories
              Expanded(
                child: Column(
                  children: [
                    Text(
                      Formatters.formatCalories(eatenCalories),
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      'Gegessen',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),

              // Center: Semi-circle Arc Gauge
              SizedBox(
                width: 170,
                height: 110,
                child: CustomPaint(
                  painter: ArcGaugePainter(
                    progress: progress,
                    arcColor: AppColors.primary,
                    bgColor: const Color(0xFFE2E8F0),
                    strokeWidth: 14.0,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        Formatters.formatCalories(remainingCalories),
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w900,
                          color: AppColors.textPrimary,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(height: 2),
                      const Text(
                        'Übrig',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                  ),
                ),
              ),

              // Right: Burned Calories
              Expanded(
                child: Column(
                  children: [
                    Text(
                      Formatters.formatCalories(burnedCalories),
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      'Verbrannt',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class ArcGaugePainter extends CustomPainter {
  final double progress;
  final Color arcColor;
  final Color bgColor;
  final double strokeWidth;

  ArcGaugePainter({
    required this.progress,
    required this.arcColor,
    required this.bgColor,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height - 10);
    final radius = (size.width / 2) - (strokeWidth / 2);

    const startAngle = math.pi * 0.85; // ~153 degrees
    const sweepAngle = math.pi * 1.3;  // Sweep across top arc

    // Draw Background Arc
    final bgPaint = Paint()
      ..color = bgColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepAngle,
      false,
      bgPaint,
    );

    // Draw Progress Arc
    if (progress > 0) {
      final activeSweep = sweepAngle * progress;
      final progressPaint = Paint()
        ..color = arcColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        activeSweep,
        false,
        progressPaint,
      );

      // Draw end-cap indicator dot
      final currentAngle = startAngle + activeSweep;
      final dotDx = center.dx + radius * math.cos(currentAngle);
      final dotDy = center.dy + radius * math.sin(currentAngle);

      final dotPaint = Paint()
        ..color = AppColors.primary
        ..style = PaintingStyle.fill;

      canvas.drawCircle(Offset(dotDx, dotDy), strokeWidth / 3, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant ArcGaugePainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.arcColor != arcColor ||
        oldDelegate.bgColor != bgColor;
  }
}
