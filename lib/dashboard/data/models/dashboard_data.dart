/// Data model for the BoostScore dashboard.
///
/// Represents all information displayed on the main dashboard
/// screen including credit score, factors, and user details.
class DashboardData {
  const DashboardData({
    required this.userName,
    required this.creditScore,
    required this.reportMonth,
    required this.reportYear,
    required this.nextReportDate,
    required this.factorsCount,
    required this.creditMixPercentage,
    required this.creditMixRating,
    required this.creditAge,
    required this.creditAgeRating,
  });

  final String userName;
  final int creditScore;
  final String reportMonth;
  final String reportYear;
  final String nextReportDate;
  final int factorsCount;
  final int creditMixPercentage;
  final String creditMixRating;
  final String creditAge;
  final String creditAgeRating;

  /// Factory constructor to create from JSON API response.
  factory DashboardData.fromJson(Map<String, dynamic> json) {
    return DashboardData(
      userName: json['userName'] as String? ?? 'User',
      creditScore: json['creditScore'] as int? ?? 0,
      reportMonth: json['reportMonth'] as String? ?? '',
      reportYear: json['reportYear'] as String? ?? '',
      nextReportDate: json['nextReportDate'] as String? ?? '',
      factorsCount: json['factorsCount'] as int? ?? 0,
      creditMixPercentage: json['creditMixPercentage'] as int? ?? 0,
      creditMixRating: json['creditMixRating'] as String? ?? '',
      creditAge: json['creditAge'] as String? ?? '',
      creditAgeRating: json['creditAgeRating'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userName': userName,
      'creditScore': creditScore,
      'reportMonth': reportMonth,
      'reportYear': reportYear,
      'nextReportDate': nextReportDate,
      'factorsCount': factorsCount,
      'creditMixPercentage': creditMixPercentage,
      'creditMixRating': creditMixRating,
      'creditAge': creditAge,
      'creditAgeRating': creditAgeRating,
    };
  }
}
