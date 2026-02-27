import 'package:flutter/material.dart';

/// Centralized color palette for the BoostScore application.
///
/// All colors used throughout the app should be referenced from here
/// to maintain consistency and make theme changes easy.
abstract final class AppColors {
  // ─── Brand / Primary ───────────────────────────────────────────
  static const Color primary = Color(0xFF1A2E50);
  static const Color primaryDark = Color(0xFF0F1B30);
  static const Color primaryLight = Color(0xFF2A4470);
  static const Color primaryVariant = Color(0xFF1D3557);
  static const Color accent = Color(0xFF4A90D9);
  static const Color accentLight = Color(0xFFD4E5F7);

  // ─── Background ────────────────────────────────────────────────
  static const Color scaffoldDark = Color(0xFF1A2E50);
  static const Color cardWhite = Color(0xFFFFFFFF);
  static const Color cardDark = Color(0xFF223A5E);
  static const Color surfaceGrey = Color(0xFFF5F5F5);

  // ─── Text ──────────────────────────────────────────────────────
  static const Color textPrimary = Color(0xFF1A1A2E);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color textWhite = Color(0xFFFFFFFF);
  static const Color textMuted = Color(0xFF9CA3AF);

  // ─── Gauge Gradient ────────────────────────────────────────────
  static const Color gaugeRed = Color(0xFFE53935);
  static const Color gaugeOrange = Color(0xFFFFA726);
  static const Color gaugeYellow = Color(0xFFFFEB3B);
  static const Color gaugeGreen = Color(0xFF66BB6A);
  static const Color gaugeDarkGreen = Color(0xFF2E7D32);
  static const Color gaugeGlow = Color(0x4D66BB6A); // 30% Green

  // ─── Rating Colors ─────────────────────────────────────────────
  static const Color ratingAverage = Color(0xFFFF8A65);
  static const Color ratingAverageTint = Color(0x16FF8A65); // ~8% Orange
  static const Color ratingExcellent = Color(0xFF66BB6A);
  static const Color ratingExcellentTint = Color(0x1666BB6A); // ~8% Green

  // ─── Status ────────────────────────────────────────────────────
  static const Color error = Color(0xFFEF4444);
  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color info = Color(0xFF3B82F6);
  static const Color successLight = Color(0xFFD1FAE5);
  static const Color errorLight = Color(0xFFFEE2E2);
  static const Color warningLight = Color(0xFFFEF3C7);
  static const Color infoLight = Color(0xFFDBEAFE);

  // ─── Action Buttons ────────────────────────────────────────────
  static const Color whatsappGreen = Color(0xFF25D366);
  static const Color profileBlue = Color(0xFF4A90D9);

  // ─── CTA ───────────────────────────────────────────────────────
  static const Color ctaDark = Color(0xFF1A2E50);
  static const Color pillYellow = Color(0xFFFFF3CD);
  static const Color pillYellowText = Color(0xFF856404);
  static const Color pillBorder = Color(0xFFE0E0E0);

  // ─── Branded Accents ──────────────────────────────────────────
  static const Color gold = Color(0xFFFFD700);
  static const Color platinum = Color(0xFFE5E4E2);
  static const Color premiumPurple = Color(0xFF6366F1);

  // ─── Borders / Dividers ────────────────────────────────────────
  static const Color border = Color(0xFFE5E7EB);
  static const Color divider = Color(0xFFF0F0F0);
}
