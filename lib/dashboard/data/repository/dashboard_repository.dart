import '../models/dashboard_data.dart';

/// Repository for dashboard data operations.
///
/// Uses mock data with simulated network delay. In production,
/// this would make actual API calls via the Dio client with
/// the Bearer token automatically attached by the interceptor.
class DashboardRepository {
  /// Fetches dashboard data from the mock API.
  ///
  /// Simulates a network request with a 1.5-second delay.
  /// The mock returns a hardcoded credit score of 808,
  /// matching the reference screenshot.
  Future<DashboardData> fetchDashboardData() async {
    // Simulate network latency
    await Future.delayed(const Duration(milliseconds: 1500));

    // Mock API response matching the provided screenshot
    return DashboardData.fromJson({
      'userName': 'shashank makkar',
      'creditScore': 808,
      'reportMonth': "Feb '26",
      'reportYear': '2026',
      'nextReportDate': "7 Mar '26",
      'factorsCount': 5,
      'creditMixPercentage': 11,
      'creditMixRating': 'average',
      'creditAge': '14y 4m',
      'creditAgeRating': 'excellent',
    });
  }
}
