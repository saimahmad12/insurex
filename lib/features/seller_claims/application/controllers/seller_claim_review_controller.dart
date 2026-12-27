import '../../../seller_shared/application/controllers/seller_record_controller.dart';
import '../../../seller_shared/application/validators/decision_reason_validator.dart';
import '../../domain/entities/seller_claim.dart';
import '../../domain/repositories/seller_claims_repository.dart';

class SellerClaimReviewController extends SellerRecordController<SellerClaim> {
  SellerClaimReviewController({
    required SellerClaimsRepository repository,
    required this.claimId,
  }) : _repository = repository;

  static const String _decisionFailure =
      'Unable to save your decision. Please try again.';

  final SellerClaimsRepository _repository;
  final String claimId;

  @override
  String get failureMessage => 'Unable to load this claim. Please try again.';

  @override
  Future<SellerClaim?> fetchRecord() => _repository.getClaimById(claimId);

  Future<bool> approve({required double amount, required String reason}) async {
    if (!_canDecide(reason) || !record!.isPayable(amount)) {
      return false;
    }
    return submit(
      () => _repository.approve(claimId, amount: amount, reason: reason.trim()),
      failureMessage: _decisionFailure,
    );
  }

  Future<bool> reject(String reason) async {
    if (!_canDecide(reason)) {
      return false;
    }
    return submit(
      () => _repository.reject(claimId, reason: reason.trim()),
      failureMessage: _decisionFailure,
    );
  }

  Future<bool> requestEvidence(String reason) async {
    if (!_canDecide(reason)) {
      return false;
    }
    return submit(
      () => _repository.requestEvidence(claimId, reason: reason.trim()),
      failureMessage: _decisionFailure,
    );
  }

  Future<bool> settle() async {
    if (!(record?.canBeSettled ?? false)) {
      return false;
    }
    return submit(
      () => _repository.settle(claimId),
      failureMessage: 'Unable to settle this claim. Please try again.',
    );
  }

  bool _canDecide(String reason) =>
      (record?.canBeDecided ?? false) &&
      DecisionReasonValidator.validate(reason) == null;
}
