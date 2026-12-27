import '../../../auth/domain/entities/seller_registration.dart';
import '../../domain/entities/seller_company_profile.dart';
import '../../domain/repositories/seller_profile_repository.dart';

class MockSellerProfileRepository implements SellerProfileRepository {
  MockSellerProfileRepository({
    this.delay = const Duration(milliseconds: 400),
    this.shouldFail = false,
    List<SellerCompanyProfile>? initialProfiles,
  }) : _profiles = <String, SellerCompanyProfile>{
         for (final SellerCompanyProfile profile
             in initialProfiles ?? <SellerCompanyProfile>[_defaultProfile])
           profile.businessEmail: profile,
       };

  static final SellerCompanyProfile _defaultProfile = SellerCompanyProfile(
    companyName: 'Approved Assurance Ltd',
    businessEmail: 'approved@insurex.test',
    registrationNumber: 'REG-SYN-20114',
    licenseNumber: 'LIC-SYN-4471',
    supportedCategories: const <InsuranceCategory>{
      InsuranceCategory.health,
      InsuranceCategory.life,
      InsuranceCategory.vehicle,
      InsuranceCategory.property,
      InsuranceCategory.travel,
    },
    contact: const SellerContactDetails(
      businessPhoneNumber: '+92 51 0000000',
      officeAddress: '12 Example Avenue, Islamabad',
      representativeName: 'Zainab Qureshi',
      representativeDesignation: RepresentativeDesignation.managingDirector,
    ),
  );

  final Duration delay;
  final Map<String, SellerCompanyProfile> _profiles;
  bool shouldFail;

  @override
  Future<SellerCompanyProfile?> getProfile(String businessEmail) async {
    await _respond();
    return _profiles[businessEmail];
  }

  @override
  Future<SellerCompanyProfile> updateContact(
    String businessEmail,
    SellerContactDetails contact,
  ) async {
    await _respond();
    final SellerCompanyProfile? current = _profiles[businessEmail];
    if (current == null) {
      throw StateError('Unknown company.');
    }
    return _profiles[businessEmail] = current.withContact(contact);
  }

  Future<void> _respond() async {
    if (delay > Duration.zero) {
      await Future<void>.delayed(delay);
    }
    if (shouldFail) {
      throw StateError('Synthetic seller profile failure.');
    }
  }
}
