import '../entities/seller_application.dart';

/// Read access, for features that only need to look at applications.
abstract interface class SellerApplicationsReader {
  Future<List<SellerApplication>> getApplications();

  Future<SellerApplication?> getApplicationById(String applicationId);
}

abstract interface class SellerApplicationsRepository
    implements SellerApplicationsReader {
  Future<SellerApplication> approve(String applicationId);

  Future<SellerApplication> reject(
    String applicationId, {
    required String reason,
  });

  Future<SellerApplication> requestDocuments(
    String applicationId, {
    required String reason,
  });
}
