import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'auth/auth_providers.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';

/// Application entry point.
///
/// Initializes Flutter bindings, wraps the app in [ProviderScope]
/// for Riverpod state management, and kicks off the auth check.
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ProviderScope(child: BoostScoreApp()));
}

/// Root widget of the BoostScore application.
///
/// Uses [MaterialApp.router] with [GoRouter] for declarative routing.
/// On first build, checks secure storage for an existing token
/// to determine if the user should go to login or dashboard.
class BoostScoreApp extends ConsumerStatefulWidget {
  const BoostScoreApp({super.key});

  @override
  ConsumerState<BoostScoreApp> createState() => _BoostScoreAppState();
}

class _BoostScoreAppState extends ConsumerState<BoostScoreApp> {
  @override
  void initState() {
    super.initState();
    // Check for existing auth token on app launch.
    // Uses Future.microtask to avoid modifying providers during build.
    Future.microtask(() {
      ref.read(authStateProvider.notifier).checkAuthStatus();
    });
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      title: 'BoostScore',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      routerConfig: router,
    );
  }
}
