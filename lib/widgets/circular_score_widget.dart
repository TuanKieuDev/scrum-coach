import 'package:flutter/material.dart';
import 'package:percent_indicator/percent_indicator.dart';
import '../utils/app_colors.dart';

class CircularScoreWidget extends StatelessWidget {
  final int scorePercentage;
  final double radius;
  final double lineWidth;
  final String? subtitle;

  const CircularScoreWidget({
    super.key,
    required this.scorePercentage,
    this.radius = 65,
    this.lineWidth = 10,
    this.subtitle,
  });

  Color get scoreColor {
    if (scorePercentage >= 85) return AppColors.success;
    if (scorePercentage >= 70) return AppColors.warning;
    return AppColors.error;
  }

  @override
  Widget build(BuildContext context) {
    final double percent = (scorePercentage / 100).clamp(0.0, 1.0);

    return CircularPercentIndicator(
      radius: radius,
      lineWidth: lineWidth,
      animation: true,
      animationDuration: 1200,
      percent: percent,
      circularStrokeCap: CircularStrokeCap.round,
      backgroundColor: scoreColor.withValues(alpha: context.isDarkMode ? 0.25 : 0.15),
      progressColor: scoreColor,
      center: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$scorePercentage',
                style: TextStyle(
                  fontSize: radius * 0.45,
                  fontWeight: FontWeight.w800,
                  color: context.textPrimary,
                  height: 1,
                ),
              ),
              Text(
                '%',
                style: TextStyle(
                  fontSize: radius * 0.22,
                  fontWeight: FontWeight.w700,
                  color: context.textSecondary,
                ),
              ),
            ],
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 4),
            Text(
              subtitle!,
              style: TextStyle(
                fontSize: radius * 0.16,
                fontWeight: FontWeight.w600,
                color: scoreColor,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
