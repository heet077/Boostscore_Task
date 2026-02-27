import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_text_styles.dart';

/// Reusable info card used on the dashboard to display
/// credit score factors like Credit Mix and Credit Age.
///
/// Features:
/// - Title (e.g., "CREDIT MIX")
/// - Rating label with color (e.g., "average" in orange)
/// - Value display (e.g., "11%")
/// - Subtitle hint (e.g., "Balance your mix")
/// - Mini progress arc on the left side
/// - Chevron for drill-down navigation
class InfoCard extends StatelessWidget {
  const InfoCard({
    super.key,
    required this.title,
    required this.rating,
    required this.ratingColor,
    required this.value,
    required this.subtitle,
    this.progressColor,
    this.onTap,
  });

  final String title;
  final String rating;
  final Color ratingColor;
  final String value;
  final String subtitle;
  final Color? progressColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    // Determine background color based on rating
    final bgColor = rating.toLowerCase() == 'excellent'
        ? AppColors.ratingExcellentTint
        : (rating.toLowerCase() == 'average'
              ? AppColors.ratingAverageTint
              : AppColors.cardWhite);

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          border: Border.all(
            color: rating.toLowerCase() == 'excellent'
                ? const Color(0xFF66BB6A).withValues(alpha: 0.3)
                : (rating.toLowerCase() == 'average'
                      ? const Color(0xFFFF8A65).withValues(alpha: 0.3)
                      : AppColors.border),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 16,
              offset: const Offset(0, 8),
            ),
            if (rating.toLowerCase() == 'excellent')
              BoxShadow(
                color: const Color(0xFF66BB6A).withValues(alpha: 0.05),
                blurRadius: 20,
                offset: const Offset(0, 4),
              ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ─── Title ─────────────────────────────────
            Text(
              title,
              style: AppTextStyles.labelMedium.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.2,
                fontSize: 10,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),

            // ─── Rating Label ──────────────────────────
            Text(
              rating.toUpperCase(),
              style: AppTextStyles.bodyLarge.copyWith(
                color: ratingColor,
                fontWeight: FontWeight.w800,
                fontSize: 14,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            // ─── Value + Mini Arc ──────────────────────
            Row(
              children: [
                // Mini progress arc with glow
                SizedBox(
                  width: 42,
                  height: 24,
                  child: CustomPaint(
                    painter: _MiniArcPainter(
                      color: progressColor ?? ratingColor,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  value,
                  style: AppTextStyles.heading2.copyWith(
                    color: AppColors.textPrimary,
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),

            // ─── Subtitle + Chevron ────────────────────
            Row(
              children: [
                Expanded(
                  child: Text(
                    subtitle,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                      fontSize: 11,
                    ),
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios,
                  size: 12,
                  color: AppColors.textSecondary.withValues(alpha: 0.6),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Paints a small decorative arc to visually represent
/// the factor's relative performance.
class _MiniArcPainter extends CustomPainter {
  _MiniArcPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(0, 0, size.width, size.height * 2);

    // Background arc (track)
    final trackPaint = Paint()
      ..color = color.withValues(alpha: 0.1)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6.0
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(rect, math.pi, math.pi, false, trackPaint);

    // Glow effect
    final glowPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6.0
      ..strokeCap = StrokeCap.round
      ..color = color.withValues(alpha: 0.3)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);

    canvas.drawArc(rect, math.pi, 2.4, false, glowPaint);

    // Filled arc with gradient
    final fillPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6.0
      ..strokeCap = StrokeCap.round
      ..shader = SweepGradient(
        center: Alignment.center,
        colors: [color.withValues(alpha: 0.6), color, color],
        stops: const [0.0, 0.5, 1.0],
      ).createShader(rect);

    canvas.drawArc(rect, math.pi, 2.4, false, fillPaint);
  }

  @override
  bool shouldRepaint(covariant _MiniArcPainter oldDelegate) {
    return color != oldDelegate.color;
  }
}
