import '../../../seller_shared/application/controllers/seller_record_controller.dart';
import '../../../seller_shared/application/validators/decision_reason_validator.dart';
import '../../domain/entities/seller_application.dart';
import '../../domain/repositories/seller_applications_repository.dart';

class SellerApplicationReviewController
    extends SellerRecordController<SellerApplication> {
  SellerApplicationReviewController({
    required SellerApplicationsRepository repository,
    required this.applicationId,
  }) : _repository = repository;

  static const String _decisionFailure =
      'Unable to save your decision. Please try again.';

  final SellerApplicationsRepository _repository;
  final String applicationId;

  @override
  String get failureMessage =>
      'Unable to load this application. Please try again.';

  @override
  Future<SellerApplication?> fetchRecord() =>
      _repository.getApplicationById(applicationId);

  Future<bool> approve() async {
    if (!(record?.canBeApproved ?? false)) {
      return false;
    }
    return submit(
      () => _repository.approve(applicationId),
      failureMessage: _decisionFailure,
    );
  }

  Future<bool> reject(String reason) async {
    if (!(record?.isOpen ?? false) ||
        DecisionReasonValidator.validate(reason) != null) {
      return false;
    }
    return submit(
      () => _repository.reject(applicationId, reason: reason.trim()),
      failureMessage: _decisionFailure,
    );
  }

  Future<bool> requestDocuments(String reason) async {
    if (!(record?.canRequestDocuments ?? false) ||
        DecisionReasonValidator.validate(reason) != null) {
      return false;
    }
    return submit(
      () => _repository.requestDocuments(applicationId, reason: reason.trim()),
      failureMessage: _decisionFailure,
    );
  }
}
