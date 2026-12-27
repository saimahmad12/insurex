import '../../../auth/domain/entities/seller_registration.dart';
import '../../../claims/domain/entities/fraud_risk_level.dart';
import '../../../seller_claims/domain/entities/seller_claim.dart';
import '../../../seller_customers/domain/entities/seller_customer.dart';
import '../../../seller_dashboard/domain/entities/seller_dashboard.dart';
import '../entities/seller_report.dart';

/// Calculates a report from policies and claims. It has no side effects.
///
/// Policies count in the month they start, claims in the month they arrive.
class SellerReportBuilder {
  const SellerReportBuilder({
    required this.categoryLabel,
    required this.monthLabel,
  });

  /// Display names are supplied from outside to keep this class free of UI code.
  final String Function(InsuranceCategory category) categoryLabel;
  final String Function(DateTime date) monthLabel;

  SellerReport build({
    required SellerReportPeriod period,
    required DateTime now,
    required List<SellerCustomer> customers,
    required List<SellerClaim> claims,
  }) {
    final DateTime start = DateTime(now.year, now.month - period.months + 1);
    bool isInPeriod(DateTime date) =>
        !date.isBefore(start) && !date.isAfter(now);

    final List<SellerCustomerPolicy> policies = <SellerCustomerPolicy>[
      for (final SellerCustomer customer in customers)
        for (final SellerCustomerPolicy policy in customer.policies)
          if (isInPeriod(policy.startDate)) policy,
    ];
    final List<SellerClaim> periodClaims = claims
        .where((SellerClaim claim) => isInPeriod(claim.submittedAt))
        .toList(growable: false);
    final List<SellerClaim> decidedClaims = periodClaims
        .where((SellerClaim claim) => _isDecided(claim))
        .toList(growable: false);

    return SellerReport(
      period: period,
      startDate: start,
      endDate: now,
      premiumCollected: _premium(policies),
      policiesSold: policies.length,
      settledAmount: periodClaims
          .where(
            (SellerClaim claim) =>
                claim.status == SellerClaimReviewStatus.settled,
          )
          .fold<double>(
            0,
            (double total, SellerClaim claim) =>
                total + (claim.decision?.approvedAmount ?? 0),
          ),
      claimsByStatus: <SellerClaimReviewStatus, int>{
        for (final SellerClaimReviewStatus status
            in SellerClaimReviewStatus.values)
          status: periodClaims
              .where((SellerClaim claim) => claim.status == status)
              .length,
      },
      claimsByRisk: <FraudRiskLevel, int>{
        for (final FraudRiskLevel level in FraudRiskLevel.values)
          level: periodClaims
              .where((SellerClaim claim) => claim.riskLevel == level)
              .length,
      },
      salesOverview: _salesOverview(period, start, policies),
      categoryPerformance: _categoryPerformance(policies),
      approvalRate: decidedClaims.isEmpty
          ? null
          : decidedClaims
                    .where(
                      (SellerClaim claim) =>
                          claim.status != SellerClaimReviewStatus.rejected,
                    )
                    .length /
                decidedClaims.length,
      averageDecisionDays: _averageDecisionDays(decidedClaims),
    );
  }

  static bool _isDecided(SellerClaim claim) => switch (claim.status) {
    SellerClaimReviewStatus.approved ||
    SellerClaimReviewStatus.rejected ||
    SellerClaimReviewStatus.settled => true,
    SellerClaimReviewStatus.underReview ||
    SellerClaimReviewStatus.evidenceRequired => false,
  };

  static double _premium(Iterable<SellerCustomerPolicy> policies) =>
      policies.fold<double>(
        0,
        (double total, SellerCustomerPolicy policy) =>
            total + policy.annualPremium,
      );

  static double? _averageDecisionDays(List<SellerClaim> claims) {
    final List<Duration> durations = <Duration>[
      for (final SellerClaim claim in claims)
        if (claim.decision case final SellerClaimDecision decision)
          decision.decidedAt.difference(claim.submittedAt),
    ];
    if (durations.isEmpty) {
      return null;
    }
    final int totalMinutes = durations.fold<int>(
      0,
      (int total, Duration duration) => total + duration.inMinutes,
    );
    return totalMinutes / durations.length / Duration.minutesPerDay;
  }

  List<SellerSalesPoint> _salesOverview(
    SellerReportPeriod period,
    DateTime start,
    List<SellerCustomerPolicy> policies,
  ) {
    return <SellerSalesPoint>[
      for (
        int offset = 0;
        offset < period.months;
        offset += period.monthsPerPoint
      )
        _salesPoint(
          DateTime(start.year, start.month + offset),
          period.monthsPerPoint,
          policies,
        ),
    ];
  }

  SellerSalesPoint _salesPoint(
    DateTime from,
    int months,
    List<SellerCustomerPolicy> policies,
  ) {
    final DateTime until = DateTime(from.year, from.month + months);
    final String firstMonth = monthLabel(from);
    return SellerSalesPoint(
      label: months == 1
          ? firstMonth
          : '$firstMonth-${monthLabel(DateTime(from.year, from.month + months - 1))}',
      premium: _premium(
        policies.where(
          (SellerCustomerPolicy policy) =>
              !policy.startDate.isBefore(from) &&
              policy.startDate.isBefore(until),
        ),
      ),
    );
  }

  List<SellerPolicyCategoryPerformance> _categoryPerformance(
    List<SellerCustomerPolicy> policies,
  ) {
    final double totalPremium = _premium(policies);
    final List<SellerPolicyCategoryPerformance> performance =
        <SellerPolicyCategoryPerformance>[];
    for (final InsuranceCategory category in InsuranceCategory.values) {
      final List<SellerCustomerPolicy> matching = policies
          .where((SellerCustomerPolicy policy) => policy.category == category)
          .toList(growable: false);
      if (matching.isEmpty) {
        continue;
      }
      final double premium = _premium(matching);
      performance.add(
        SellerPolicyCategoryPerformance(
          category: categoryLabel(category),
          activePolicies: matching.length,
          premiumCollected: premium,
          share: totalPremium == 0 ? 0 : premium / totalPremium,
        ),
      );
    }
    return performance..sort(
      (
        SellerPolicyCategoryPerformance first,
        SellerPolicyCategoryPerformance second,
      ) => second.premiumCollected.compareTo(first.premiumCollected),
    );
  }
}
