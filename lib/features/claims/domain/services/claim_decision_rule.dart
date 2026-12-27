import '../entities/fraud_risk_level.dart';

enum ClaimOutcome { pending, approved, rejected, moreEvidenceRequired }

/// The only place that decides a claim. Nobody approves or rejects by hand.
///
/// The score ranges behind each level are in [fraudRiskLevelForScore].
ClaimOutcome claimOutcomeForRisk(FraudRiskLevel level) => switch (level) {
  FraudRiskLevel.pending => ClaimOutcome.pending,
  FraudRiskLevel.low => ClaimOutcome.approved,
  FraudRiskLevel.medium => ClaimOutcome.moreEvidenceRequired,
  FraudRiskLevel.high => ClaimOutcome.rejected,
};
