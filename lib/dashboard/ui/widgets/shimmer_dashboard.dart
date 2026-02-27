import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import '../../../core/constants/app_spacing.dart';

/// Shimmer loading skeleton for the dashboard screen.
///
/// Mirrors the layout of the actual dashboard content:
/// - Header area placeholder
/// - Gauge area placeholder (semi-circle)
/// - Factors button placeholder
/// - Two card placeholders
///
/// Uses the shimmer package to create a polished loading effect.
class ShimmerDashboard extends StatelessWidget {
  const ShimmerDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: Colors.grey.shade300,
      highlightColor: Colors.grey.shade100,
      child: Padding(
        padding: AppSpacing.paddingAllMd,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ─── Greeting Placeholder ──────────────────
            _buildBox(width: 200, height: 20),
            const SizedBox(height: AppSpacing.sm),
            _buildBox(width: 260, height: 14),
            const SizedBox(height: AppSpacing.xl),

            // ─── Gauge Placeholder ─────────────────────
            Center(
              child: Container(
                width: 240,
                height: 140,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(120),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            // ─── Factors Button Placeholder ────────────
            Center(child: _buildBox(width: 220, height: 36, radius: 20)),
            const SizedBox(height: AppSpacing.lg),

            // ─── Card Placeholders ─────────────────────
            Row(
              children: [
                Expanded(child: _buildBox(height: 160, radius: 12)),
                const SizedBox(width: AppSpacing.md),
                Expanded(child: _buildBox(height: 160, radius: 12)),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),

            // ─── CTA Placeholder ───────────────────────
            _buildBox(height: 48, radius: 12),
          ],
        ),
      ),
    );
  }

  Widget _buildBox({double? width, required double height, double radius = 8}) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}
