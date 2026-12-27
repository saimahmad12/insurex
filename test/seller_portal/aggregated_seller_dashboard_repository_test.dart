import 'package:flutter_test/flutter_test.dart';
import 'package:insurancex/features/auth/domain/entities/seller_registration.dart';
import 'package:insurancex/features/seller_applications/data/repositories/mock_seller_applications_repository.dart';
import 'package:insurancex/features/seller_claims/data/repositories/mock_seller_claims_repository.dart';
import 'package:insurancex/features/seller_customers/data/repositories/mock_seller_customers_repository.dart';
import 'package:insurancex/features/seller_dashboard/domain/entities/seller_dashboard.dart';
import 'package:insurancex/features/seller_products/data/repositories/mock_seller_products_repository.dart';
import 'package:insurancex/features/seller_reports/data/repositories/aggregated_seller_reports_repository.dart';
import 'package:insurancex/features/seller_reports/domain/services/seller_report_builder.dart';
import 'package:insurancex/features/seller_shared/presentation/formatters/seller_formatters.dart';
import 'package:insurancex/seller_portal/aggregated_seller_dashboard_repository.dart';

void main() {
  late MockSellerApplicationsRepository applications;
  late MockSellerClaimsRepository claims;
  late AggregatedSellerDashboardRepository dashboard;

  setUp(() {
    final MockSellerCustomersRepository customers =
        MockSellerCustomersRepository(delay: Duration.zero);
    applications = MockSellerApplicationsRepository(
      delay: Duration.zero,
      onApproved: (application) async => customers.issuePolicyFor(application),
    );
    claims = MockSellerClaimsRepository(delay: Duration.zero);
    dashboard = AggregatedSellerDashboardRepository(
      productsReader: MockSellerProductsRepository(delay: Duration.zero),
      applicationsReader: applications,
      claimsReader: claims,
      customersReader: customers,
      reportsReader: AggregatedSellerReportsRepository(
        customersReader: customers,
        claimsReader: claims,
        builder: SellerReportBuilder(
          categoryLabel: (InsuranceCategory category) => category.name,
          monthLabel: SellerFormatters.month,
        ),
      ),
      categoryLabel: (InsuranceCategory category) => category.name,
    );
  });

  Future<SellerDashboard> load() =>
      dashboard.getDashboard(businessEmail: 'approved@insurex.test');

  test('figures match the records of the other tabs', () async {
    final SellerDashboard result = await load();
    expect(result.summary.pendingApplications, 3);
    expect(result.summary.activePolicies, 7);
    expect(result.summary.openClaims, 2);
    expect(result.summary.premiumCollected, 359000);
    expect(result.summary.pendingSettlements, 1295000);
    expect(
      result.recentClaims.map((SellerRecentClaim claim) => claim.reference),
      <String>['CLM-SYN-7826', 'CLM-SYN-7824', 'CLM-SYN-7821'],
    );
    expect(
      result.recentClaims.map((SellerRecentClaim claim) => claim.status),
      <SellerClaimStatus>[
        SellerClaimStatus.underReview,
        SellerClaimStatus.rejected,
        SellerClaimStatus.settlementReady,
      ],
    );
    expect(result.recentApplications, hasLength(3));
  });

  test('decisions change the figures', () async {
    await applications.approve('APP-SYN-1048');
    await claims.settle('CLM-SYN-7815');
    final SellerDashboard result = await load();
    expect(result.summary.pendingApplications, 2);
    expect(result.summary.activePolicies, 8);
    expect(result.summary.premiumCollected, 407000);
    expect(result.summary.pendingSettlements, 385000);
  });
}
