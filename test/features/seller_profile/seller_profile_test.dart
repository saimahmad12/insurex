import 'package:flutter_test/flutter_test.dart';
import 'package:insurancex/features/auth/application/validators/seller_auth_validator.dart';
import 'package:insurancex/features/auth/domain/entities/seller_registration.dart';
import 'package:insurancex/features/profile/data/repositories/mock_auth_session_repository.dart';
import 'package:insurancex/features/seller_profile/application/controllers/seller_profile_controller.dart';
import 'package:insurancex/features/seller_profile/application/controllers/seller_profile_edit_controller.dart';
import 'package:insurancex/features/seller_profile/data/repositories/mock_seller_profile_repository.dart';
import 'package:insurancex/features/seller_profile/domain/entities/seller_company_profile.dart';
import 'package:insurancex/features/seller_shared/application/controllers/seller_record_controller.dart';

void main() {
  const String email = 'approved@insurex.test';
  late MockSellerProfileRepository repository;

  setUp(() {
    repository = MockSellerProfileRepository(delay: Duration.zero);
  });

  Future<SellerProfileEditController> editController() async =>
      SellerProfileEditController(
        repository: repository,
        validator: const SellerAuthValidator(),
        profile: (await repository.getProfile(email))!,
      );

  test('saves contact details and keeps verified fields', () async {
    final SellerProfileEditController controller = await editController();
    controller.selectDesignation(RepresentativeDesignation.director);
    expect(
      await controller.save(
        businessPhoneNumber: ' +92 21 1111111 ',
        officeAddress: '5 Example Road, Karachi',
        representativeName: 'Ali Raza',
      ),
      isTrue,
    );
    final SellerCompanyProfile saved = (await repository.getProfile(email))!;
    expect(saved.contact.businessPhoneNumber, '+92 21 1111111');
    expect(
      saved.contact.representativeDesignation,
      RepresentativeDesignation.director,
    );
    expect(saved.licenseNumber, controller.profile.licenseNumber);
  });

  test('rejects invalid details without saving', () async {
    final SellerProfileEditController controller = await editController();
    expect(
      await controller.save(
        businessPhoneNumber: '12',
        officeAddress: '',
        representativeName: '',
      ),
      isFalse,
    );
    for (final SellerRegistrationField field in <SellerRegistrationField>[
      SellerRegistrationField.businessPhoneNumber,
      SellerRegistrationField.officeAddress,
      SellerRegistrationField.authorizedRepresentativeName,
    ]) {
      expect(controller.errorFor(field), isNotNull);
    }
    final SellerCompanyProfile stored = (await repository.getProfile(email))!;
    expect(stored.contact.representativeName, 'Zainab Qureshi');
  });

  test('reports a save failure', () async {
    final SellerProfileEditController controller = await editController();
    repository.shouldFail = true;
    expect(
      await controller.save(
        businessPhoneNumber: '+92 21 1111111',
        officeAddress: '5 Example Road, Karachi',
        representativeName: 'Ali Raza',
      ),
      isFalse,
    );
    expect(controller.errorMessage, isNotNull);
    expect(controller.isSaving, isFalse);
  });

  test('logout ends the session or reports the failure', () async {
    final MockAuthSessionRepository session = MockAuthSessionRepository(
      delay: Duration.zero,
    );
    final SellerProfileController controller = SellerProfileController(
      repository: repository,
      sessionRepository: session,
      businessEmail: email,
    );
    await controller.load();
    expect(controller.status, SellerRecordStatus.loaded);
    expect(await controller.logout(), isTrue);
    expect(session.sessionActive, isFalse);

    final SellerProfileController failing = SellerProfileController(
      repository: repository,
      sessionRepository: MockAuthSessionRepository(
        delay: Duration.zero,
        failLogout: true,
      ),
      businessEmail: email,
    );
    expect(await failing.logout(), isFalse);
    expect(failing.actionErrorMessage, isNotNull);
  });
}
