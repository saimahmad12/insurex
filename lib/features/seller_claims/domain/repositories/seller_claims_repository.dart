import '../entities/seller_claim.dart';

/// Read access, for features that only need to look at claims.
abstract interface class SellerClaimsReader {
  Future<List<SellerClaim>> getClaims();

  Future<SellerClaim?> getClaimById(String claimId);
}

/// Claims are decided automatically, so a company can only settle them.
abstract interface class SellerClaimsRepository implements SellerClaimsReader {
  Future<SellerClaim> settle(String claimId);
}
