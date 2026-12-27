import '../../../seller_claims/domain/entities/seller_claim.dart';
import '../../../seller_claims/domain/repositories/seller_claims_repository.dart';
import '../../../seller_customers/domain/entities/seller_customer.dart';
import '../../../seller_customers/domain/repositories/seller_customers_reader.dart';
import '../../domain/entities/seller_report.dart';
import '../../domain/repositories/seller_reports_reader.dart';
import '../../domain/services/seller_report_builder.dart';

/// Builds reports from the customers and claims the company already has.
class AggregatedSellerReportsRepository implements SellerReportsReader {
  AggregatedSellerReportsRepository({
    required SellerCustomersReader customersReader,
    required SellerClaimsReader claimsReader,
    required SellerReportBuilder builder,
    DateTime Function()? clock,
  }) : _customersReader = customersReader,
       _claimsReader = claimsReader,
       _builder = builder,
       _clock = clock ?? DateTime.now;

  final SellerCustomersReader _customersReader;
  final SellerClaimsReader _claimsReader;
  final SellerReportBuilder _builder;
  final DateTime Function() _clock;

  @override
  Future<SellerReport> getReport(SellerReportPeriod period) async {
    final (List<SellerCustomer> customers, List<SellerClaim> claims) = await (
      _customersReader.getCustomers(),
      _claimsReader.getClaims(),
    ).wait;
    return _builder.build(
      period: period,
      now: _clock(),
      customers: customers,
      claims: claims,
    );
  }
}
