import '../../../claims/domain/entities/fraud_risk_level.dart';
import '../../../seller_shared/application/controllers/seller_list_controller.dart';
import '../../domain/entities/seller_claim.dart';
import '../../domain/repositories/seller_claims_repository.dart';

enum SellerClaimFilter { open, highRisk, toSettle, rejected, settled, all }

class SellerClaimsController
    extends SellerListController<SellerClaim, SellerClaimFilter> {
  SellerClaimsController({required SellerClaimsReader repository})
    : _repository = repository,
      super(initialFilter: SellerClaimFilter.open);

  final SellerClaimsReader _repository;

  @override
  String get failureMessage => 'Unable to load claims. Please try again.';

  @override
  Future<List<SellerClaim>> fetchItems() => _repository.getClaims();

  @override
  bool matchesFilter(SellerClaim item, SellerClaimFilter filter) {
    return switch (filter) {
      SellerClaimFilter.all => true,
      SellerClaimFilter.open => item.isOpen,
      SellerClaimFilter.highRisk =>
        item.isOpen && item.riskLevel == FraudRiskLevel.high,
      SellerClaimFilter.toSettle => item.canBeSettled,
      SellerClaimFilter.rejected =>
        item.status == SellerClaimReviewStatus.rejected,
      SellerClaimFilter.settled =>
        item.status == SellerClaimReviewStatus.settled,
    };
  }

  @override
  String searchableText(SellerClaim item) =>
      '${item.id} ${item.policyHolderName} ${item.policyNumber} ${item.productName}';

  /// Riskiest claims first, then the ones waiting longest.
  @override
  int compareItems(SellerClaim first, SellerClaim second) {
    final int byRisk = _priority(
      first.riskLevel,
    ).compareTo(_priority(second.riskLevel));
    return byRisk != 0
        ? byRisk
        : first.submittedAt.compareTo(second.submittedAt);
  }

  static int _priority(FraudRiskLevel level) => switch (level) {
    FraudRiskLevel.high => 0,
    FraudRiskLevel.pending => 1,
    FraudRiskLevel.medium => 2,
    FraudRiskLevel.low => 3,
  };
}
