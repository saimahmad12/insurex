import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:insurancex/features/auth/domain/entities/seller_registration.dart';
import 'package:insurancex/features/claims/domain/entities/fraud_risk_level.dart';
import 'package:insurancex/features/seller_claims/data/repositories/mock_seller_claims_repository.dart';
import 'package:insurancex/features/seller_claims/domain/entities/seller_claim.dart';
import 'package:insurancex/features/seller_customers/data/repositories/mock_seller_customers_repository.dart';
import 'package:insurancex/features/seller_dashboard/domain/entities/seller_dashboard.dart';
import 'package:insurancex/features/seller_reports/application/controllers/seller_reports_controller.dart';
import 'package:insurancex/features/seller_reports/data/repositories/aggregated_seller_reports_repository.dart';
import 'package:insurancex/features/seller_reports/domain/entities/seller_report.dart';
import 'package:insurancex/features/seller_reports/domain/repositories/seller_reports_reader.dart';
import 'package:insurancex/features/seller_reports/domain/services/seller_report_builder.dart';
import 'package:insurancex/features/seller_shared/application/controllers/seller_record_controller.dart';
import 'package:insurancex/features/seller_shared/presentation/formatters/seller_formatters.dart';

void main() {
  final SellerReportBuilder builder = SellerReportBuilder(
    categoryLabel: (InsuranceCategory category) => category.name,
    monthLabel: SellerFormatters.month,
  );
  DateTime clock() => DateTime(2026, 9, 20, 12);

  late AggregatedSellerReportsRepository repository;

  setUp(() {
    repository = AggregatedSellerReportsRepository(
      customersReader: MockSellerCustomersRepository(
        delay: Duration.zero,
        clock: clock,
      ),
      claimsReader: MockSellerClaimsRepository(
        delay: Duration.zero,
        clock: clock,
      ),
      builder: builder,
      clock: clock,
    );
  });

  test('yearly report covers all active policies and every claim', () async {
    final SellerReport report = await repository.getReport(
      SellerReportPeriod.year,
    );
    expect(report.startDate, DateTime(2025, 10));
    expect(report.policiesSold, 7);
    expect(report.premiumCollected, 359000);
    expect(report.totalClaims, 7);
    expect(report.settledAmount, 240000);
    expect(report.approvalRate, closeTo(3 / 5, 0.001));
    // The AI score decides a claim five minutes after it arrives.
    expect(
      report.averageDecisionDays,
      closeTo(5 / Duration.minutesPerDay, 0.0001),
    );
    expect(report.claimsByStatus[SellerClaimReviewStatus.underReview], 1);
    expect(report.claimsByRisk[FraudRiskLevel.high], 2);
    expect(report.claimsByRisk[FraudRiskLevel.pending], 1);
  });

  test('chart and category totals add up to the premium', () async {
    for (final SellerReportPeriod period in SellerReportPeriod.values) {
      final SellerReport report = await repository.getReport(period);
      expect(
        report.salesOverview.fold<double>(
          0,
          (double sum, SellerSalesPoint point) => sum + point.premium,
        ),
        report.premiumCollected,
      );
      expect(
        report.categoryPerformance.fold<double>(
          0,
          (double sum, SellerPolicyCategoryPerformance item) =>
              sum + item.share,
        ),
        closeTo(1, 0.001),
      );
    }
  });

  test('periods limit the months and group the yearly chart', () async {
    final SellerReport quarter = await repository.getReport(
      SellerReportPeriod.threeMonths,
    );
    expect(
      quarter.salesOverview.map((SellerSalesPoint point) => point.label),
      <String>['Jul', 'Aug', 'Sep'],
    );
    expect(quarter.policiesSold, 4);
    expect(quarter.totalClaims, 6);

    final SellerReport year = await repository.getReport(
      SellerReportPeriod.year,
    );
    expect(
      year.salesOverview.map((SellerSalesPoint point) => point.label),
      <String>['Oct-Dec', 'Jan-Mar', 'Apr-Jun', 'Jul-Sep'],
    );
  });

  test('a report without activity has no rates', () {
    final SellerReport report = builder.build(
      period: SellerReportPeriod.sixMonths,
      now: clock(),
      customers: const [],
      claims: const [],
    );
    expect(report.isEmpty, isTrue);
    expect(report.approvalRate, isNull);
    expect(report.averageDecisionDays, isNull);
  });

  test('changing the period mid-request loads the latest period', () async {
    final _DelayedReports delayed = _DelayedReports(repository);
    final SellerReportsController controller = SellerReportsController(
      repository: delayed,
    );
    final Future<void> loading = controller.load();
    await controller.changePeriod(SellerReportPeriod.threeMonths);
    delayed.gate.complete();
    await loading;
    expect(controller.status, SellerRecordStatus.loaded);
    expect(controller.record!.period, SellerReportPeriod.threeMonths);
  });
}

class _DelayedReports implements SellerReportsReader {
  _DelayedReports(this._inner);

  final SellerReportsReader _inner;
  final Completer<void> gate = Completer<void>();

  @override
  Future<SellerReport> getReport(SellerReportPeriod period) async {
    await gate.future;
    return _inner.getReport(period);
  }
}
