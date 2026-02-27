import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/dashboard_data.dart';
import '../data/repository/dashboard_repository.dart';

/// Provider for [DashboardRepository].
final dashboardRepositoryProvider = Provider<DashboardRepository>((ref) {
  return DashboardRepository();
});

/// Main dashboard data provider.
///
/// Uses [AsyncNotifierProvider] for proper loading/error/data
/// state management via [AsyncValue]. The provider automatically
/// handles:
/// - Loading state (shows shimmer skeleton)
/// - Data state (shows dashboard content)
/// - Error state (shows error UI with retry)
final dashboardProvider =
    AsyncNotifierProvider<DashboardNotifier, DashboardData>(() {
      return DashboardNotifier();
    });

/// Notifier that manages dashboard data fetching and state.
///
/// Follows the pattern: UI → Provider → Repository → API
class DashboardNotifier extends AsyncNotifier<DashboardData> {
  @override
  Future<DashboardData> build() async {
    final repo = ref.watch(dashboardRepositoryProvider);
    return await repo.fetchDashboardData();
  }

  /// Refreshes dashboard data — called by retry/pull-to-refresh.
  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final repo = ref.read(dashboardRepositoryProvider);
      return await repo.fetchDashboardData();
    });
  }
}
