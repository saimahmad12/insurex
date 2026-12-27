import '../../../claims/domain/services/claim_decision_rule.dart';
import '../entities/seller_claim.dart';

/// Applies the automatic decision to a claim that is still under review.
///
/// Claims without an AI result, and already decided claims, stay unchanged.
class SellerClaimAutoDecision {
  const SellerClaimAutoDecision();

  SellerClaim apply(SellerClaim claim) {
    final DateTime? decidedAt = claim.aiResult?.analysisTimestamp;
    if (claim.status != SellerClaimReviewStatus.underReview ||
        decidedAt == null) {
      return claim;
    }
    final int score = claim.aiResult!.fraudRiskScore;
    return switch (claimOutcomeForRisk(claim.riskLevel)) {
      ClaimOutcome.pending => claim,
      ClaimOutcome.approved => claim.copyWith(
        status: SellerClaimReviewStatus.approved,
        decision: SellerClaimDecision(
          reason: 'Approved automatically: low risk score ($score%).',
          decidedAt: decidedAt,
          approvedAmount: claim.maximumPayable,
        ),
      ),
      ClaimOutcome.rejected => claim.copyWith(
        status: SellerClaimReviewStatus.rejected,
        decision: SellerClaimDecision(
          reason: 'Rejected automatically: high risk score ($score%).',
          decidedAt: decidedAt,
        ),
      ),
      ClaimOutcome.moreEvidenceRequired => claim.copyWith(
        status: SellerClaimReviewStatus.evidenceRequired,
        decision: SellerClaimDecision(
          reason:
              'More evidence requested automatically: medium risk score ($score%).',
          decidedAt: decidedAt,
        ),
      ),
    };
  }
}
