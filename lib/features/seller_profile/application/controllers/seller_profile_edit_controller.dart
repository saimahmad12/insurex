import 'package:flutter/foundation.dart';

import '../../../auth/application/validators/seller_auth_validator.dart';
import '../../../auth/domain/entities/seller_registration.dart';
import '../../domain/entities/seller_company_profile.dart';
import '../../domain/repositories/seller_profile_repository.dart';

class SellerProfileEditController extends ChangeNotifier {
  SellerProfileEditController({
    required SellerProfileRepository repository,
    required SellerAuthValidator validator,
    required this.profile,
  }) : _repository = repository,
       _validator = validator,
       _designation = profile.contact.representativeDesignation;

  final SellerProfileRepository _repository;
  final SellerAuthValidator _validator;
  final SellerCompanyProfile profile;

  RepresentativeDesignation _designation;
  Map<SellerRegistrationField, String> _errors =
      const <SellerRegistrationField, String>{};
  String? _errorMessage;
  bool _isSaving = false;
  bool _isDisposed = false;

  RepresentativeDesignation get designation => _designation;
  String? get errorMessage => _errorMessage;
  bool get isSaving => _isSaving;

  String? errorFor(SellerRegistrationField field) => _errors[field];

  void selectDesignation(RepresentativeDesignation? designation) {
    if (designation != null) {
      _designation = designation;
      _notifyListenersSafely();
    }
  }

  void clearError(SellerRegistrationField field) {
    if (!_errors.containsKey(field)) {
      return;
    }
    _errors = <SellerRegistrationField, String>{..._errors}..remove(field);
    _notifyListenersSafely();
  }

  /// Returns true once the new contact details are saved.
  Future<bool> save({
    required String businessPhoneNumber,
    required String officeAddress,
    required String representativeName,
  }) async {
    if (_isSaving) {
      return false;
    }
    _errorMessage = null;
    _errors = _validator.validateContactDetails(
      businessPhoneNumber: businessPhoneNumber,
      officeAddress: officeAddress,
      authorizedRepresentativeName: representativeName,
    );
    if (_errors.isNotEmpty) {
      _errorMessage = 'Please correct the highlighted fields.';
      _notifyListenersSafely();
      return false;
    }

    _isSaving = true;
    _notifyListenersSafely();
    bool saved = false;
    try {
      await _repository.updateContact(
        profile.businessEmail,
        SellerContactDetails(
          businessPhoneNumber: businessPhoneNumber.trim(),
          officeAddress: officeAddress.trim(),
          representativeName: representativeName.trim(),
          representativeDesignation: _designation,
        ),
      );
      saved = true;
    } catch (_) {
      _errorMessage = 'Unable to save the profile. Please try again.';
    }
    _isSaving = false;
    _notifyListenersSafely();
    return saved;
  }

  void _notifyListenersSafely() {
    if (!_isDisposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
