import '../../../profile/domain/repositories/auth_session_repository.dart';
import '../../../seller_shared/application/controllers/seller_record_controller.dart';
import '../../domain/entities/seller_company_profile.dart';
import '../../domain/repositories/seller_profile_repository.dart';

class SellerProfileController
    extends SellerRecordController<SellerCompanyProfile> {
  SellerProfileController({
    required SellerProfileRepository repository,
    required AuthSessionRepository sessionRepository,
    required this.businessEmail,
  }) : _repository = repository,
       _sessionRepository = sessionRepository;

  final SellerProfileRepository _repository;
  final AuthSessionRepository _sessionRepository;
  final String businessEmail;

  @override
  String get failureMessage =>
      'Unable to load the company profile. Please try again.';

  @override
  Future<SellerCompanyProfile?> fetchRecord() =>
      _repository.getProfile(businessEmail);

  Future<bool> logout() => submitAction(
    _sessionRepository.logout,
    failureMessage: 'Unable to log out. Please try again.',
  );
}
