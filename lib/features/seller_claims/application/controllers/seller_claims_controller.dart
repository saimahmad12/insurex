import '../../../seller_shared/application/controllers/seller_list_controller.dart';
import '../../domain/entities/seller_claim.dart';
import '../../domain/repositories/seller_claims_repository.dart';

enum SellerClaimFilter { all, toSettle, open, rejected, settled }

class SellerClaimsController
    extends SellerListController<SellerClaim, SellerClaimFilter> {
  SellerClaimsController({required SellerClaimsReader repository})
    : _repository = repository,
      super(initialFilter: SellerClaimFilter.all);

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

  /// Newest claims first.
  @override
  int compareItems(SellerClaim first, SellerClaim second) =>
      second.submittedAt.compareTo(first.submittedAt);
}
