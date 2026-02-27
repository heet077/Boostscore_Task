import 'package:flutter/material.dart';

/// Consistent spacing system used throughout the BoostScore app.
///
/// Uses a 4px base unit. All spacing, padding, and margin values
/// should reference these constants to avoid magic numbers.
abstract final class AppSpacing {
  // ─── Base Spacing ──────────────────────────────────────────────
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 16.0;
  static const double lg = 24.0;
  static const double xl = 32.0;
  static const double xxl = 48.0;

  // ─── Component-Specific ────────────────────────────────────────
  static const double cardPadding = 20.0;
  static const double screenPadding = 16.0;
  static const double sectionGap = 24.0;
  static const double buttonHeight = 48.0;
  static const double inputHeight = 56.0;
  static const double iconButtonSize = 48.0;

  // ─── Border Radius ─────────────────────────────────────────────
  static const double radiusSm = 8.0;
  static const double radiusMd = 12.0;
  static const double radiusLg = 16.0;
  static const double radiusXl = 24.0;
  static const double radiusRound = 100.0;

  // ─── Convenience EdgeInsets ────────────────────────────────────
  static const EdgeInsets paddingAllSm = EdgeInsets.all(sm);
  static const EdgeInsets paddingAllMd = EdgeInsets.all(md);
  static const EdgeInsets paddingAllLg = EdgeInsets.all(lg);
  static const EdgeInsets paddingHorizontalMd = EdgeInsets.symmetric(
    horizontal: md,
  );
  static const EdgeInsets paddingHorizontalLg = EdgeInsets.symmetric(
    horizontal: lg,
  );
  static const EdgeInsets paddingScreen = EdgeInsets.symmetric(
    horizontal: screenPadding,
  );
}
