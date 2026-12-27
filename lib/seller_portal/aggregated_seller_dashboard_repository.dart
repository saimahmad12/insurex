import '../features/auth/domain/entities/seller_registration.dart';
import '../features/seller_applications/domain/entities/seller_application.dart';
import '../features/seller_applications/domain/repositories/seller_applications_repository.dart';
import '../features/seller_claims/domain/entities/seller_claim.dart';
import '../features/seller_claims/domain/repositories/seller_claims_repository.dart';
import '../features/seller_customers/domain/entities/seller_customer.dart';
import '../features/seller_customers/domain/repositories/seller_customers_reader.dart';
import '../features/seller_dashboard/domain/entities/seller_dashboard.dart';
import '../features/seller_dashboard/domain/repositories/seller_dashboard_repository.dart';
import '../features/seller_products/domain/entities/seller_product.dart';
import '../features/seller_products/domain/repositories/seller_products_repository.dart';
import '../features/seller_reports/domain/entities/seller_report.dart';
import '../features/seller_reports/domain/repositories/seller_reports_reader.dart';

/// Builds the Home figures from the same data the other tabs show, so a
/// decision made in one tab is visible on Home after a refresh.
///
/// It only depends on read access and can never change a record.
class AggregatedSellerDashboardRepository implements SellerDashboardRepository {
  AggregatedSellerDashboardRepository({
    required SellerProductsReader productsReader,
    required SellerApplicationsReader applicationsReader,
    required SellerClaimsReader claimsReader,
    required SellerCustomersReader customersReader,
    required SellerReportsReader reportsReader,
    required String Function(InsuranceCategory category) categoryLabel,
    DateTime Function()? clock,
  }) : _productsReader = productsReader,
       _applicationsReader = applicationsReader,
       _claimsReader = claimsReader,
       _customersReader = customersReader,
       _reportsReader = reportsReader,
       _categoryLabel = categoryLabel,
       _clock = clock ?? DateTime.now;

  static const int _recentItemCount = 3;

  final SellerProductsReader _productsReader;
  final SellerApplicationsReader _applicationsReader;
  final SellerClaimsReader _claimsReader;
  final SellerCustomersReader _customersReader;
  final SellerReportsReader _reportsReader;
  final String Function(InsuranceCategory category) _categoryLabel;
  final DateTime Function() _clock;

  @override
  Future<SellerDashboard> getDashboard({required String businessEmail}) async {
    final (
      List<SellerProduct> products,
      List<SellerApplication> applications,
      List<SellerClaim> claims,
      List<SellerCustomer> customers,
      SellerReport yearReport,
      SellerReport recentReport,
    ) = await (
      _productsReader.getProducts(),
      _applicationsReader.getApplications(),
      _claimsReader.getClaims(),
      _customersReader.getCustomers(),
      _reportsReader.getReport(SellerReportPeriod.year),
      _reportsReader.getReport(SellerReportPeriod.sixMonths),
    ).wait;

    return SellerDashboard(
      summary: SellerDashboardSummary(
        activeProducts: products
            .where((SellerProduct product) => product.isActive)
            .length,
        pendingApplications: applications
            .where((SellerApplication application) => application.isOpen)
            .length,
        activePolicies: customers.fold<int>(
          0,
          (int total, SellerCustomer customer) =>
              total + customer.activePolicies.length,
        ),
        openClaims: claims.where((SellerClaim claim) => claim.isOpen).length,
        premiumCollected: yearReport.premiumCollected,
        pendingSettlements: claims
            .where((SellerClaim claim) => claim.canBeSettled)
            .fold<double>(
              0,
              (double total, SellerClaim claim) =>
                  total + (claim.decision?.approvedAmount ?? 0),
            ),
      ),
      recentApplications: _recent(
        applications,
        (SellerApplication application) => application.submittedAt,
      ).map(_recentApplication).toList(growable: false),
      recentClaims: _recent(
        claims,
        (SellerClaim claim) => claim.submittedAt,
      ).map(_recentClaim).toList(growable: false),
      salesOverview: recentReport.policiesSold == 0
          ? const <SellerSalesPoint>[]
          : recentReport.salesOverview,
      categoryPerformance: yearReport.categoryPerformance,
      generatedAt: _clock(),
    );
  }

  static Iterable<T> _recent<T>(List<T> items, DateTime Function(T) dateOf) {
    final List<T> sorted = items.toList()
      ..sort((T first, T second) => dateOf(second).compareTo(dateOf(first)));
    return sorted.take(_recentItemCount);
  }

  static SellerRecentApplication _recentApplication(
    SellerApplication application,
  ) {
    return SellerRecentApplication(
      reference: application.id,
      applicantName: application.applicantName,
      productName: application.productName,
      submittedAt: application.submittedAt,
      status: switch (application.status) {
        SellerApplicationReviewStatus.awaitingReview =>
          SellerApplicationStatus.awaitingReview,
        SellerApplicationReviewStatus.documentsRequired =>
          SellerApplicationStatus.documentsRequired,
        SellerApplicationReviewStatus.approved =>
          SellerApplicationStatus.approved,
        SellerApplicationReviewStatus.rejected =>
          SellerApplicationStatus.rejected,
      },
    );
  }

  SellerRecentClaim _recentClaim(SellerClaim claim) {
    return SellerRecentClaim(
      reference: claim.id,
      policyHolderName: claim.policyHolderName,
      category: _categoryLabel(claim.category),
      claimedAmount: claim.claimedAmount,
      submittedAt: claim.submittedAt,
      status: switch (claim.status) {
        SellerClaimReviewStatus.underReview => SellerClaimStatus.underReview,
        SellerClaimReviewStatus.evidenceRequired =>
          SellerClaimStatus.evidenceRequired,
        SellerClaimReviewStatus.approved => SellerClaimStatus.settlementReady,
        SellerClaimReviewStatus.rejected => SellerClaimStatus.rejected,
        SellerClaimReviewStatus.settled => SellerClaimStatus.settled,
      },
    );
  }
}
