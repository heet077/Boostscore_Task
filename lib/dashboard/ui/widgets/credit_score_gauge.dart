import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';

/// Credit Score Gauge — the centerpiece of the BoostScore dashboard.
///
/// Renders a half-circle arc gauge (300–900 scale) using [CustomPainter].
/// No third-party gauge libraries are used.
///
/// Architecture:
/// ┌─────────────────────────────────────────┐
/// │  SizedBox (constrains overall size)     │
/// │  ├─ CustomPaint (_CreditGaugePainter)   │
/// │  │  ├─ Background track (grey arc)      │
/// │  │  ├─ Gradient arc (red→green)         │
/// │  │  ├─ Tick marks at regular intervals  │
/// │  │  └─ Pointer triangle at score angle  │
/// │  └─ Positioned score text (center)      │
/// │  └─ Labels ("300" left, "900" right)    │
/// └─────────────────────────────────────────┘
class CreditScoreGauge extends StatefulWidget {
  const CreditScoreGauge({
    super.key,
    required this.score,
    this.minScore = 300,
    this.maxScore = 900,
  });

  final int score;
  final int minScore;
  final int maxScore;

  @override
  State<CreditScoreGauge> createState() => _CreditScoreGaugeState();
}

class _CreditScoreGaugeState extends State<CreditScoreGauge>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );

    _animation = Tween<double>(
      begin: widget.minScore.toDouble(),
      end: widget.score.toDouble(),
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutQuart));

    _controller.forward();
  }

  @override
  void didUpdateWidget(CreditScoreGauge oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.score != widget.score) {
      _animation =
          Tween<double>(
            begin: _animation.value,
            end: widget.score.toDouble(),
          ).animate(
            CurvedAnimation(parent: _controller, curve: Curves.easeOutQuart),
          );
      _controller.reset();
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final gaugeSize = constraints.maxWidth.clamp(200.0, 360.0);
        final gaugeHeight = gaugeSize * 0.65;

        return AnimatedBuilder(
          animation: _animation,
          builder: (context, child) {
            final currentScore = _animation.value;

            return SizedBox(
              width: gaugeSize,
              height: gaugeHeight,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // ─── Gauge Arc ─────────────────────────────
                  CustomPaint(
                    size: Size(gaugeSize, gaugeHeight),
                    painter: _CreditGaugePainter(
                      score: currentScore,
                      minScore: widget.minScore.toDouble(),
                      maxScore: widget.maxScore.toDouble(),
                    ),
                  ),

                  // ─── Center Score Display ──────────────────
                  Positioned(
                    bottom: gaugeHeight * 0.15,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          currentScore.toInt().toString(),
                          style: AppTextStyles.scoreDisplay.copyWith(
                            fontSize: gaugeSize * 0.15,
                            color: const Color(0xFF2E7D32),
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.5,
                          ),
                        ),
                        // const SizedBox(width: 4),
                        // Icon(
                        //   Icons.arrow_drop_down_rounded,
                        //   size: gaugeSize * 0.08,
                        //   color: const Color(0xFF223A5E), // Dark Navy arrow
                        // ),
                      ],
                    ),
                  ),

                  // ─── Min Label (300) ───────────────────────
                  Positioned(
                    bottom: 0,
                    left: gaugeSize * 0.16,
                    child: Text(
                      '${widget.minScore}',
                      style: AppTextStyles.labelLarge.copyWith(
                        color: const Color(0xFF6B7280),
                        fontWeight: FontWeight.w700,
                        fontSize: gaugeSize * 0.05,
                      ),
                    ),
                  ),

                  // ─── Max Label (900) ───────────────────────
                  Positioned(
                    bottom: 0,
                    right: gaugeSize * 0.16,
                    child: Text(
                      '${widget.maxScore}',
                      style: AppTextStyles.labelLarge.copyWith(
                        color: const Color(0xFF6B7280),
                        fontWeight: FontWeight.bold,
                        fontSize: gaugeSize * 0.05,
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

/// Enhanced CustomPainter with 3D needle and glossy gradient.
class _CreditGaugePainter extends CustomPainter {
  _CreditGaugePainter({
    required this.score,
    required this.minScore,
    required this.maxScore,
  });

  final double score;
  final double minScore;
  final double maxScore;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.88);
    final radius = size.width * 0.38;
    final strokeWidth = size.width * 0.07;

    // ─── 0. Background Subtle Glow ──────────────────
    final bgGlowPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth * 1.5
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 20)
      ..color = AppColors.gaugeGlow.withValues(alpha: 0.1);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      math.pi,
      math.pi,
      false,
      bgGlowPaint,
    );

    // ─── 1. Background Track (Shadowed Neumorphic) ────
    final trackPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.05)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      math.pi,
      math.pi,
      false,
      trackPaint,
    );

    // ─── 2. Vibrant Smooth Gradient Arc ────────────────
    final arcRect = Rect.fromCircle(center: center, radius: radius);
    final fillPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..shader = SweepGradient(
        center: Alignment.center,
        transform: const GradientRotation(math.pi / 2),
        colors: const [
          Color(0xFF1B5E20), // Dark Green (Bottom - hidden)
          Color(0xFFFF2D2D), // Deep Red (Left - start)
          Color(0xFFFF8C2D), // Orange
          Color(0xFFFFC82D), // Amber/Yellow
          Color(0xFF64DD17), // Bright Green
          Color(0xFF1B5E20), // Dark Green (Right - end)
          Color(0xFF1B5E20), // Dark Green (Bottom - hidden)
        ],
        stops: const [0.0, 0.25, 0.375, 0.5, 0.625, 0.75, 1.0],
      ).createShader(arcRect);

    canvas.drawArc(arcRect, math.pi, math.pi, false, fillPaint);

    final arcColors = const [
      Color(0xFFFF2D2D), // Deep Red
      Color(0xFFFF8C2D), // Deep Orange
      Color(0xFFFFC82D), // Amber/Yellow
      Color(0xFF64DD17), // Bright Green
      Color(0xFF1B5E20), // Dark Green
    ];

    // ─── 3. Colored Inner Lines ───────────────────────
    _drawColoredInnerLines(canvas, center, radius, strokeWidth, arcColors);

    // ─── 4. Glossy 3D Needle ─────────────────────────
    _draw3DNeedle(canvas, center, radius, strokeWidth);

    // ─── 6. Pivot Center ──────────────────────────────
    _drawPivot(canvas, center);
  }

  void _drawColoredInnerLines(
    Canvas canvas,
    Offset center,
    double radius,
    double strokeWidth,
    List<Color> colors,
  ) {
    const totalLines = 60;
    final innerRadius = radius - strokeWidth - 1;
    final lineLength = 14.0;

    for (int i = 0; i <= totalLines; i++) {
      final angle = math.pi + (i / totalLines) * math.pi;

      // Determine color based on segment
      final segmentFraction = (i / totalLines);
      final colorIndex = (segmentFraction * colors.length).floor().clamp(
        0,
        colors.length - 1,
      );

      final linePaint = Paint()
        ..color = colors[colorIndex].withValues(alpha: 0.8)
        ..strokeWidth = 1.2
        ..strokeCap = StrokeCap.round;

      final start = Offset(
        center.dx + innerRadius * math.cos(angle),
        center.dy + innerRadius * math.sin(angle),
      );
      final end = Offset(
        center.dx + (innerRadius - lineLength) * math.cos(angle),
        center.dy + (innerRadius - lineLength) * math.sin(angle),
      );

      canvas.drawLine(start, end, linePaint);
    }
  }

  void _draw3DNeedle(
    Canvas canvas,
    Offset center,
    double radius,
    double strokeWidth,
  ) {
    final normalized = ((score - minScore) / (maxScore - minScore)).clamp(
      0.0,
      1.0,
    );
    final angle = math.pi + normalized * math.pi;

    final needleLength = radius + strokeWidth / 2 + 10;
    final tip = Offset(
      center.dx + needleLength * math.cos(angle),
      center.dy + needleLength * math.sin(angle),
    );

    // Needle Base (perpendicular width)
    final baseWidth = 8.0;
    final bLeft = Offset(
      center.dx + baseWidth * math.cos(angle - math.pi / 2),
      center.dy + baseWidth * math.sin(angle - math.pi / 2),
    );
    final bRight = Offset(
      center.dx + baseWidth * math.cos(angle + math.pi / 2),
      center.dy + baseWidth * math.sin(angle + math.pi / 2),
    );

    // ─── Needle Shadow ──────────────────────────────
    final shadowPath = Path()
      ..moveTo(bLeft.dx + 2, bLeft.dy + 3)
      ..lineTo(tip.dx + 2, tip.dy + 3)
      ..lineTo(bRight.dx + 2, bRight.dy + 3)
      ..close();
    canvas.drawPath(
      shadowPath,
      Paint()
        ..color = Colors.black.withValues(alpha: 0.15)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    );

    // ─── Needle Body ────────────────────────────────
    final needlePaint = Paint()
      ..shader = LinearGradient(
        colors: [
          AppColors.textPrimary,
          AppColors.textPrimary.withValues(alpha: 0.8),
        ],
      ).createShader(Rect.fromPoints(center, tip));

    final needlePath = Path()
      ..moveTo(bLeft.dx, bLeft.dy)
      ..lineTo(tip.dx, tip.dy)
      ..lineTo(bRight.dx, bRight.dy)
      ..close();
    canvas.drawPath(needlePath, needlePaint);

    // ─── Glossy Highlight ────────────────────────────
    final glossPath = Path()
      ..moveTo(bLeft.dx, bLeft.dy)
      ..lineTo(tip.dx, tip.dy)
      ..lineTo(center.dx, center.dy)
      ..close();
    canvas.drawPath(
      glossPath,
      Paint()..color = Colors.white.withValues(alpha: 0.15),
    );
  }

  void _drawPivot(Canvas canvas, Offset center) {
    // Neumorphic pivot effect
    canvas.drawCircle(
      center,
      12,
      Paint()
        ..color = Colors.white
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2),
    );
    canvas.drawCircle(
      center,
      8,
      Paint()
        ..color = AppColors.textPrimary
        ..style = PaintingStyle.fill,
    );
    // Tiny light reflection on pivot
    canvas.drawCircle(
      center.translate(-2, -2),
      2,
      Paint()..color = Colors.white.withValues(alpha: 0.5),
    );
  }

  @override
  bool shouldRepaint(covariant _CreditGaugePainter oldDelegate) {
    return score != oldDelegate.score;
  }
}
