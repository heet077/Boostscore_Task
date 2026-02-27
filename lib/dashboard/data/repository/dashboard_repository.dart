import '../models/dashboard_data.dart';

class DashboardRepository {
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
