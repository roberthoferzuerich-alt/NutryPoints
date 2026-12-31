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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final duration = disableAnimations
        ? Duration.zero
        : const Duration(milliseconds: 900);
    final textPrimary = isDark
        ? AppColors.darkTextPrimary
        : AppColors.textPrimary;
    final textSecondary = isDark
        ? AppColors.darkTextSecondary
        : AppColors.textSecondary;
    final trackColor = isDark
        ? AppColors.darkSurfaceVariant
        : const Color(0xFFE7EFEA);

    return Semantics(
      label:
          'Kalorienübersicht: ${Formatters.formatCalories(eatenCalories)} gegessen, '
          '${Formatters.formatCalories(remainingCalories)} übrig, '
          '${Formatters.formatCalories(burnedCalories)} verbrannt',
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Left: Eaten Calories
            Expanded(
              child: _CalorieStatColumn(
                value: eatenCalories,
                label: 'Gegessen',
                icon: Icons.restaurant_rounded,
                iconColor: isDark ? AppColors.darkPrimary : AppColors.primary,
                textPrimary: textPrimary,
                textSecondary: textSecondary,
                duration: duration,
              ),
            ),

            // Center: Animated Circular Ring with Gradient & Count-Up
            SizedBox(
              width: 158,
              height: 158,
              child: TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0, end: progress),
                duration: duration,
                curve: Curves.easeOutCubic,
                builder: (context, animatedProgress, _) {
                  return CustomPaint(
                    painter: RingGaugePainter(
                      progress: animatedProgress,
                      bgColor: trackColor,
                      startColor: isDark
                          ? const Color(0xFF34D399)
                          : AppColors.primaryGradientStart,
                      endColor: isDark
                          ? const Color(0xFF059669)
                          : AppColors.primaryGradientEnd,
                      strokeWidth: 14.0,
                    ),
                    child: Center(
                      child: TweenAnimationBuilder<double>(
                        tween: Tween<double>(
                          begin: 0,
                          end: remainingCalories.toDouble(),
                        ),
                        duration: duration,
                        curve: Curves.easeOutCubic,
                        builder: (context, animatedValue, _) {
                          return Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                Formatters.formatCalories(animatedValue),
                                style: TextStyle(
                                  fontSize: 30,
                                  fontWeight: FontWeight.w800,
                                  color: textPrimary,
                                  letterSpacing: -0.8,
                                  height: 1.05,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Übrig',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: textSecondary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'von ${Formatters.formatCalories(targetCalories)}',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w500,
                                  color: textSecondary.withValues(alpha: 0.8),
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  );
                },
              ),
            ),

            // Right: Burned Calories
            Expanded(
              child: _CalorieStatColumn(
                value: burnedCalories,
                label: 'Verbrannt',
                icon: Icons.local_fire_department_rounded,
                iconColor: AppColors.fat,
                textPrimary: textPrimary,
                textSecondary: textSecondary,
                duration: duration,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CalorieStatColumn extends StatelessWidget {
  final int value;
  final String label;
  final IconData icon;
  final Color iconColor;
  final Color textPrimary;
  final Color textSecondary;
  final Duration duration;

  const _CalorieStatColumn({
    required this.value,
    required this.label,
    required this.icon,
    required this.iconColor,
    required this.textPrimary,
    required this.textSecondary,
    required this.duration,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: iconColor.withValues(alpha: 0.14),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 17, color: iconColor),
        ),
        const SizedBox(height: 8),
        TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0, end: value.toDouble()),
          duration: duration,
          curve: Curves.easeOutCubic,
          builder: (context, animatedValue, _) {
            return Text(
              Formatters.formatCalories(animatedValue),
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: textPrimary,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            );
          },
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: textSecondary,
          ),
        ),
      ],
    );
  }
}

class RingGaugePainter extends CustomPainter {
  final double progress;
  final Color bgColor;
  final Color startColor;
  final Color endColor;
  final double strokeWidth;

  RingGaugePainter({
    required this.progress,
    required this.bgColor,
    required this.startColor,
    required this.endColor,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) / 2) - (strokeWidth / 2);
    final rect = Rect.fromCircle(center: center, radius: radius);

    // Background track ring
    final bgPaint = Paint()
      ..color = bgColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, bgPaint);

    // Active progress ring with smooth sweep gradient
    if (progress > 0) {
      const startAngle = -math.pi / 2;
      final activeSweep = (2 * math.pi) * progress.clamp(0.0, 1.0);

      final gradient = SweepGradient(
        startAngle: 0,
        endAngle: 2 * math.pi,
        colors: [startColor, endColor, startColor],
        stops: const [0.0, 0.55, 1.0],
        transform: const GradientRotation(-math.pi / 2),
      );

      final progressPaint = Paint()
        ..shader = gradient.createShader(rect)
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round;

      canvas.drawArc(rect, startAngle, activeSweep, false, progressPaint);

      // Subtle glowing end-cap dot
      final currentAngle = startAngle + activeSweep;
      final dotDx = center.dx + radius * math.cos(currentAngle);
      final dotDy = center.dy + radius * math.sin(currentAngle);
      final dotOffset = Offset(dotDx, dotDy);

      canvas.drawCircle(
        dotOffset,
        strokeWidth / 2.2,
        Paint()..color = Colors.white,
      );
      canvas.drawCircle(
        dotOffset,
        strokeWidth / 3.2,
        Paint()..color = startColor,
      );
    }
  }

  @override
  bool shouldRepaint(covariant RingGaugePainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.bgColor != bgColor ||
        oldDelegate.startColor != startColor ||
        oldDelegate.endColor != endColor;
  }
}
