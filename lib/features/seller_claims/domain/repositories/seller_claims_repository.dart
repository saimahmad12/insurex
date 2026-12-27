import '../entities/seller_claim.dart';

/// Read access, for features that only need to look at claims.
abstract interface class SellerClaimsReader {
  Future<List<SellerClaim>> getClaims();

  Future<SellerClaim?> getClaimById(String claimId);
}

abstract interface class SellerClaimsRepository implements SellerClaimsReader {
  Future<SellerClaim> approve(
    String claimId, {
    required double amount,
    required String reason,
  });

  Future<SellerClaim> reject(String claimId, {required String reason});

  Future<SellerClaim> requestEvidence(String claimId, {required String reason});

  Future<SellerClaim> settle(String claimId);
}
