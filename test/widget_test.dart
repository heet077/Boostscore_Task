import 'package:flutter_test/flutter_test.dart';
import 'package:boostscore/auth/data/models/auth_state.dart';
import 'package:boostscore/dashboard/data/models/dashboard_data.dart';

void main() {
  group('AuthState', () {
    test('initial state is correct', () {
      const state = AuthState();
      expect(state.status, AuthStatus.initial);
      expect(state.isAuthenticated, false);
      expect(state.token, isNull);
    });

    test('authenticated state reports isAuthenticated true', () {
      const state = AuthState(
        status: AuthStatus.authenticated,
        token: 'test_token',
      );
      expect(state.isAuthenticated, true);
    });

    test('copyWith preserves unchanged fields', () {
      const state = AuthState(
        status: AuthStatus.authenticated,
        token: 'old_token',
        emailOrPhone: 'test@test.com',
      );
      final updated = state.copyWith(status: AuthStatus.loading);
      expect(updated.status, AuthStatus.loading);
      expect(updated.token, 'old_token');
      expect(updated.emailOrPhone, 'test@test.com');
    });
  });

  group('DashboardData', () {
    test('fromJson creates valid model', () {
      final data = DashboardData.fromJson({
        'userName': 'Test User',
        'creditScore': 750,
        'reportMonth': "Jan '26",
        'reportYear': '2026',
        'nextReportDate': "7 Feb '26",
        'factorsCount': 5,
        'creditMixPercentage': 15,
        'creditMixRating': 'good',
        'creditAge': '10y 2m',
        'creditAgeRating': 'excellent',
      });

      expect(data.userName, 'Test User');
      expect(data.creditScore, 750);
      expect(data.factorsCount, 5);
    });

    test('toJson round-trips correctly', () {
      final original = DashboardData(
        userName: 'Test',
        creditScore: 808,
        reportMonth: "Feb '26",
        reportYear: '2026',
        nextReportDate: "7 Mar '26",
        factorsCount: 5,
        creditMixPercentage: 11,
        creditMixRating: 'average',
        creditAge: '14y 4m',
        creditAgeRating: 'excellent',
      );
      final json = original.toJson();
      final restored = DashboardData.fromJson(json);
      expect(restored.creditScore, original.creditScore);
      expect(restored.userName, original.userName);
    });
  });
}
