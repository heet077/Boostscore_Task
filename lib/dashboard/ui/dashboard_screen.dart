import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../auth/auth_providers.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_text_styles.dart';
import '../../shared/widgets/info_card.dart';
import '../../shared/widgets/pill_button.dart';
import '../data/models/dashboard_data.dart';
import '../providers/dashboard_providers.dart';
import 'widgets/credit_score_gauge.dart';
import 'widgets/shimmer_dashboard.dart';

/// Dashboard screen — the main screen after successful authentication.
///
/// Displays the user's credit score, factors, and actionable insights.
/// Implements all UI states: loading (shimmer), data, error, and empty.
/// Uses [AnimatedSwitcher] for smooth transitions between states.
///
/// Layout structure:
/// ┌──────────────────────────────────────┐
/// │ Blue Header Section                  │
/// │  ├ "Start Improvement Plan Now" pill │
/// │  ├ WhatsApp circle button            │
/// │  └ Profile circle button             │
/// ├──────────────────────────────────────┤
/// │ White Content Container              │
/// │  ├ Greeting + Next Report Date       │
/// │  ├ CreditScoreGauge (CustomPainter)  │
/// │  ├ "Credit Score Factors" pill       │
/// │  ├ InfoCard (Credit Mix)             │
/// │  ├ InfoCard (Credit Age)             │
/// │  └ "Detailed Insights" CTA          │
/// └──────────────────────────────────────┘
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboardAsync = ref.watch(dashboardProvider);
    final screenSize = MediaQuery.sizeOf(context);
    final isTablet = screenSize.width > 600;

    return Scaffold(
      backgroundColor: AppColors.scaffoldDark,
      body: SafeArea(
        child: Column(
          children: [
            // ─── Blue Header Section ───────────────────
            _buildHeader(context, ref, isTablet),

            // ─── White Content Container ───────────────
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: Color(0xFFF8FAFC), // Soft Slate-White background
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(AppSpacing.radiusXl),
                    topRight: Radius.circular(AppSpacing.radiusXl),
                  ),
                ),
                child: ClipRRect(
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(AppSpacing.radiusXl),
                    topRight: Radius.circular(AppSpacing.radiusXl),
                  ),
                  child: dashboardAsync.when(
                    loading: () =>
                        const ShimmerDashboard(key: ValueKey('loading')),
                    error: (error, _) => _buildErrorState(ref, error),
                    data: (data) {
                      // Simulate empty state check
                      if (data.creditScore == 0) {
                        return _buildEmptyState(ref);
                      }
                      return _buildDashboardContent(context, data, isTablet);
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Simplified header with logo and a row of circular action buttons.
  Widget _buildHeader(BuildContext context, WidgetRef ref, bool isTablet) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        isTablet ? AppSpacing.xl : AppSpacing.md,
        AppSpacing.md,
        isTablet ? AppSpacing.xl : AppSpacing.md,
        AppSpacing.md,
      ),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.primaryDark, AppColors.primary],
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Enlarged Brand Logo
          Image.asset(
            'assets/logo.png',
            height: isTablet ? 60 : 50,
            fit: BoxFit.contain,
          ),

          // Action Buttons Row (Consolidated)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Start Improvement (Magic wand)
              _CircleActionButton(
                icon: Icons.auto_awesome,
                backgroundColor: AppColors.pillYellow,
                iconColor: AppColors.pillYellowText,
                onTap: () {},
              ),
              const SizedBox(width: AppSpacing.sm),

              // WhatsApp
              _CircleActionButton(
                icon: FontAwesomeIcons.whatsapp,
                backgroundColor: AppColors.whatsappGreen,
                onTap: () {},
              ),
              const SizedBox(width: AppSpacing.sm),

              // Profile
              _CircleActionButton(
                icon: Icons.person_outline,
                backgroundColor: AppColors.profileBlue,
                onTap: () => _showLogoutDialog(context, ref),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Shows a simple, beautiful, and colorful logout confirmation dialog.
  void _showLogoutDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 40),
        child: Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.12),
                blurRadius: 25,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Vibrant Top Accent Bar
              Container(
                height: 6,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppColors.primary, AppColors.accent],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: Column(
                  children: [
                    // Branded Icon with soft tint
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.error.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.logout_rounded,
                        color: AppColors.error,
                        size: 28,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Log out?',
                      style: AppTextStyles.heading3.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w900,
                        fontSize: 22,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'You will need to login again to access your credit score details.',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: AppColors.textSecondary,
                        fontSize: 14,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 28),
                    Row(
                      children: [
                        Expanded(
                          child: TextButton(
                            onPressed: () => Navigator.pop(ctx),
                            style: TextButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            child: Text(
                              'Cancel',
                              style: AppTextStyles.labelLarge.copyWith(
                                color: AppColors.textSecondary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () {
                              Navigator.pop(ctx);
                              ref.read(authStateProvider.notifier).logout();
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.error,
                              foregroundColor: Colors.white,
                              elevation: 4,
                              shadowColor: AppColors.error.withValues(
                                alpha: 0.3,
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            child: Text(
                              'Log out',
                              style: AppTextStyles.labelLarge.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Main dashboard content — visible after data loads.
  Widget _buildDashboardContent(
    BuildContext context,
    DashboardData data,
    bool isTablet,
  ) {
    return _StaggeredListAnimator(
      isTablet: isTablet,
      children: [
        // ─── Greeting + Next Report ──────────────────
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Hi, ${data.userName}!',
                    style: AppTextStyles.greeting.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.3,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "Here's your Credit Score for ${data.reportMonth}",
                    style: AppTextStyles.subtitle.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  'Next Report on:',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                    fontSize: 11,
                  ),
                ),
                Text(
                  data.nextReportDate,
                  style: AppTextStyles.labelLarge.copyWith(
                    color: AppColors.accent,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),

        // ─── Credit Score Gauge ──────────────────────
        Center(child: CreditScoreGauge(score: data.creditScore)),
        const SizedBox(height: AppSpacing.lg),

        // ─── Credit Score Factors Section ────────────
        Center(
          child: Column(
            children: [
              PillButton(
                label: 'CREDIT SCORE FACTORS',
                icon: Icons.grid_view_rounded,
                backgroundColor: AppColors.cardWhite,
                textColor: AppColors.textPrimary,
                borderColor: AppColors.border.withValues(alpha: 0.8),
                fontSize: 10,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg,
                  vertical: AppSpacing.sm,
                ),
                onPressed: () {},
              ),
              const SizedBox(height: AppSpacing.xs),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.accentLight.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppColors.primary.withValues(alpha: 0.1),
                  ),
                ),
                child: Text(
                  '${data.factorsCount} factors found',
                  style: AppTextStyles.labelSmall.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w900,
                    fontSize: 10,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),

        // ─── Info Cards (Credit Mix + Credit Age) ────
        _buildInfoCards(data, isTablet),
        const SizedBox(height: AppSpacing.xl),

        // ─── Detailed Insights CTA ──────────────────
        Container(
          width: double.infinity,
          height: 56,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            color: const Color(0xFF223A5E), // Solid Dark Navy
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF223A5E).withValues(alpha: 0.25),
                blurRadius: 12,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: ElevatedButton(
            onPressed: () {},
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.transparent,
              foregroundColor: AppColors.textWhite,
              shadowColor: Colors.transparent,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.insights_rounded,
                  size: 20,
                  color: Colors.white,
                ),
                const SizedBox(width: AppSpacing.md),
                Text(
                  'VIEW DETAILED INSIGHTS',
                  style: AppTextStyles.buttonText.copyWith(
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.2,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
      ],
    );
  }

  /// Builds the Credit Mix and Credit Age info cards.
  ///
  /// On tablets, cards are displayed side by side with more spacing.
  /// On mobile, they use a responsive row layout.
  Widget _buildInfoCards(DashboardData data, bool isTablet) {
    return Row(
      children: [
        Expanded(
          child: InfoCard(
            title: 'CREDIT MIX',
            rating: data.creditMixRating,
            ratingColor: AppColors.ratingAverage,
            value: '${data.creditMixPercentage}%',
            subtitle: 'Balance your mix',
            progressColor: AppColors.ratingAverage,
          ),
        ),
        SizedBox(width: isTablet ? AppSpacing.lg : AppSpacing.md),
        Expanded(
          child: InfoCard(
            title: 'CREDIT AGE',
            rating: data.creditAgeRating,
            ratingColor: AppColors.ratingExcellent,
            value: data.creditAge,
            subtitle: 'Check account ages',
            progressColor: AppColors.ratingExcellent,
          ),
        ),
      ],
    );
  }

  /// Error state UI with retry button.
  Widget _buildErrorState(WidgetRef ref, Object error) {
    return Center(
      key: const ValueKey('error'),
      child: Padding(
        padding: AppSpacing.paddingAllLg,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: AppColors.error),
            const SizedBox(height: AppSpacing.md),
            Text(
              'Something went wrong',
              style: AppTextStyles.heading3.copyWith(
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              error.toString(),
              style: AppTextStyles.bodySmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.lg),
            SizedBox(
              width: 180,
              child: ElevatedButton.icon(
                onPressed: () {
                  ref.read(dashboardProvider.notifier).refresh();
                },
                icon: const Icon(Icons.refresh, size: 18),
                label: Text('Retry', style: AppTextStyles.buttonText),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Empty state UI shown when no dashboard data exists.
  Widget _buildEmptyState(WidgetRef ref) {
    return Center(
      key: const ValueKey('empty'),
      child: Padding(
        padding: AppSpacing.paddingAllLg,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppColors.info.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.insert_chart_outlined_rounded,
                size: 64,
                color: AppColors.info,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'No Report Yet',
              style: AppTextStyles.heading3.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Your credit reports will appear here once they are generated.',
              style: AppTextStyles.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.xl),
            SizedBox(
              width: 180,
              child: ElevatedButton.icon(
                onPressed: () {
                  ref.read(dashboardProvider.notifier).refresh();
                },
                icon: const Icon(Icons.refresh, size: 18),
                label: Text('Check Again', style: AppTextStyles.buttonText),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Small circular action button used in the dashboard header
/// for WhatsApp and Profile shortcuts.
class _CircleActionButton extends StatelessWidget {
  const _CircleActionButton({
    required this.icon,
    required this.backgroundColor,
    required this.onTap,
    this.iconColor = AppColors.textWhite,
  });

  final IconData icon;
  final Color backgroundColor;
  final Color iconColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: AppSpacing.iconButtonSize,
        height: AppSpacing.iconButtonSize,
        decoration: BoxDecoration(
          color: backgroundColor,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: iconColor, size: 22),
      ),
    );
  }
}

/// Helper widget to animate a list of children with a staggered delay.
class _StaggeredListAnimator extends StatefulWidget {
  const _StaggeredListAnimator({
    required this.children,
    required this.isTablet,
  });

  final List<Widget> children;
  final bool isTablet;

  @override
  State<_StaggeredListAnimator> createState() => _StaggeredListAnimatorState();
}

class _StaggeredListAnimatorState extends State<_StaggeredListAnimator>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      key: const ValueKey('data'),
      padding: EdgeInsets.only(
        left: widget.isTablet ? AppSpacing.xl : AppSpacing.md,
        right: widget.isTablet ? AppSpacing.xl : AppSpacing.md,
        top: AppSpacing.md,
        bottom: AppSpacing.cardPadding,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: List.generate(widget.children.length, (index) {
          final child = widget.children[index];
          final start = index * 0.1;
          final end = (start + 0.6).clamp(0.0, 1.0);

          return _AnimatedItem(
            animation: CurvedAnimation(
              parent: _controller,
              curve: Interval(start, end, curve: Curves.easeOutQuart),
            ),
            child: child,
          );
        }),
      ),
    );
  }
}

class _AnimatedItem extends StatelessWidget {
  const _AnimatedItem({required this.animation, required this.child});

  final Animation<double> animation;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: animation,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.2),
          end: Offset.zero,
        ).animate(animation),
        child: child,
      ),
    );
  }
}
