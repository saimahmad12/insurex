import '../../../auth/domain/entities/seller_registration.dart';

/// The details an approved company may change without a new review.
class SellerContactDetails {
  const SellerContactDetails({
    required this.businessPhoneNumber,
    required this.officeAddress,
    required this.representativeName,
    required this.representativeDesignation,
  });

  final String businessPhoneNumber;
  final String officeAddress;
  final String representativeName;
  final RepresentativeDesignation representativeDesignation;
}

class SellerCompanyProfile {
  SellerCompanyProfile({
    required this.companyName,
    required this.businessEmail,
    required this.registrationNumber,
    required this.licenseNumber,
    required this.contact,
    required Set<InsuranceCategory> supportedCategories,
  }) : supportedCategories = Set<InsuranceCategory>.unmodifiable(
         supportedCategories,
       );

  /// The identity fields were verified by an administrator and stay locked.
  final String companyName;
  final String businessEmail;
  final String registrationNumber;
  final String licenseNumber;
  final Set<InsuranceCategory> supportedCategories;
  final SellerContactDetails contact;

  SellerCompanyProfile withContact(SellerContactDetails contact) {
    return SellerCompanyProfile(
      companyName: companyName,
      businessEmail: businessEmail,
      registrationNumber: registrationNumber,
      licenseNumber: licenseNumber,
      supportedCategories: supportedCategories,
      contact: contact,
    );
  }
}
