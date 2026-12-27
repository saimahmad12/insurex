import '../entities/seller_company_profile.dart';

abstract interface class SellerProfileRepository {
  Future<SellerCompanyProfile?> getProfile(String businessEmail);

  Future<SellerCompanyProfile> updateContact(
    String businessEmail,
    SellerContactDetails contact,
  );
}
