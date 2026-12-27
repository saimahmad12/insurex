import '../../../seller_shared/application/controllers/seller_record_controller.dart';
import '../../domain/entities/seller_claim.dart';
import '../../domain/repositories/seller_claims_repository.dart';

class SellerClaimDetailsController extends SellerRecordController<SellerClaim> {
  SellerClaimDetailsController({
    required SellerClaimsRepository repository,
    required this.claimId,
  }) : _repository = repository;

  final SellerClaimsRepository _repository;
  final String claimId;

  @override
  String get failureMessage => 'Unable to load this claim. Please try again.';

  @override
  Future<SellerClaim?> fetchRecord() => _repository.getClaimById(claimId);

  Future<bool> settle() async {
    if (!(record?.canBeSettled ?? false)) {
      return false;
    }
    return submit(
      () => _repository.settle(claimId),
      failureMessage: 'Unable to settle this claim. Please try again.',
    );
  }
}
