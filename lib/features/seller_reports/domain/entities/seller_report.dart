import '../../../claims/domain/entities/fraud_risk_level.dart';
import '../../../seller_claims/domain/entities/seller_claim.dart';
import '../../../seller_dashboard/domain/entities/seller_dashboard.dart';

enum SellerReportPeriod {
  threeMonths(months: 3, monthsPerPoint: 1),
  sixMonths(months: 6, monthsPerPoint: 1),
  year(months: 12, monthsPerPoint: 3);

  const SellerReportPeriod({
    required this.months,
    required this.monthsPerPoint,
  });

  final int months;

  /// How many months one bar of the sales chart covers.
  final int monthsPerPoint;
}

class SellerReport {
  SellerReport({
    required this.period,
    required this.startDate,
    required this.endDate,
    required this.premiumCollected,
    required this.policiesSold,
    required this.settledAmount,
    required Map<SellerClaimReviewStatus, int> claimsByStatus,
    required Map<FraudRiskLevel, int> claimsByRisk,
    required List<SellerSalesPoint> salesOverview,
    required List<SellerPolicyCategoryPerformance> categoryPerformance,
    this.approvalRate,
    this.averageDecisionDays,
  }) : claimsByStatus = Map<SellerClaimReviewStatus, int>.unmodifiable(
         claimsByStatus,
       ),
       claimsByRisk = Map<FraudRiskLevel, int>.unmodifiable(claimsByRisk),
       salesOverview = List<SellerSalesPoint>.unmodifiable(salesOverview),
       categoryPerformance = List<SellerPolicyCategoryPerformance>.unmodifiable(
         categoryPerformance,
       );

  final SellerReportPeriod period;
  final DateTime startDate;
  final DateTime endDate;
  final double premiumCollected;
  final int policiesSold;
  final double settledAmount;
  final Map<SellerClaimReviewStatus, int> claimsByStatus;
  final Map<FraudRiskLevel, int> claimsByRisk;
  final List<SellerSalesPoint> salesOverview;
  final List<SellerPolicyCategoryPerformance> categoryPerformance;

  /// Share of decided claims that were approved; null without any decision.
  final double? approvalRate;

  /// Average days from submission to decision; null without any decision.
  final double? averageDecisionDays;

  int get totalClaims =>
      claimsByStatus.values.fold(0, (int total, int count) => total + count);

  bool get isEmpty => policiesSold == 0 && totalClaims == 0;
}
