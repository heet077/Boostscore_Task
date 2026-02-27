import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../auth/auth_providers.dart';
import '../../auth/data/models/auth_state.dart';
import '../../auth/ui/login_screen.dart';
import '../../auth/ui/otp_screen.dart';
import '../../dashboard/ui/dashboard_screen.dart';

/// Application route paths — centralized to avoid hardcoded strings.
abstract final class AppRoutes {
  static const String login = '/login';
  static const String otp = '/otp';
  static const String dashboard = '/dashboard';
}

/// Provider for [GoRouter] so it can react to auth state changes.
///
/// The router watches [authStateProvider] and redirects accordingly:
/// - Unauthenticated users trying to access `/dashboard` → sent to `/login`
/// - Authenticated users on `/login` or `/otp` → sent to `/dashboard`
/// - OTP-sent state → navigates to `/otp`
final appRouterProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);

  return GoRouter(
    initialLocation: AppRoutes.login,
    debugLogDiagnostics: false,
    redirect: (context, state) {
      final isLoggedIn = authState.isAuthenticated;
      final isOnLogin = state.matchedLocation == AppRoutes.login;
      final isOnOtp = state.matchedLocation == AppRoutes.otp;
      final isOtpSent = authState.status == AuthStatus.otpSent;

      // Authenticated → go to dashboard
      if (isLoggedIn && (isOnLogin || isOnOtp)) {
        return AppRoutes.dashboard;
      }

      // Not authenticated and trying to access protected route
      if (!isLoggedIn &&
          !isOnLogin &&
          !isOnOtp &&
          authState.status != AuthStatus.loading &&
          authState.status != AuthStatus.initial) {
        return AppRoutes.login;
      }

      // OTP sent → navigate to OTP screen
      if (isOtpSent && isOnLogin) {
        return AppRoutes.otp;
      }

      return null; // No redirect
    },
    routes: [
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.otp,
        builder: (context, state) => const OtpScreen(),
      ),
      GoRoute(
        path: AppRoutes.dashboard,
        builder: (context, state) => const DashboardScreen(),
      ),
    ],
  );
});
