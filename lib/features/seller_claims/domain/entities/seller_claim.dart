import 'dart:math' as math;

import '../../../auth/domain/entities/seller_registration.dart';
import '../../../claims/domain/entities/ai_verification_result.dart';
import '../../../claims/domain/entities/blockchain_claim_record.dart';
import '../../../claims/domain/entities/fraud_risk_level.dart';

enum SellerClaimReviewStatus {
  underReview,
  evidenceRequired,
  approved,
  rejected,
  settled,
}

class SellerClaimEvidence {
  const SellerClaimEvidence({
    required this.fileName,
    required this.uploadedAt,
    this.classification,
  });

  final String fileName;
  final DateTime uploadedAt;

  /// Null until the AI service has analysed the file.
  final EvidenceClassification? classification;
}

class SellerClaimDecision {
  const SellerClaimDecision({
    required this.reason,
    required this.decidedAt,
    this.approvedAmount,
  });

  final String reason;
  final DateTime decidedAt;
  final double? approvedAmount;
}

class SellerClaim {
  SellerClaim({
    required this.id,
    required this.policyNumber,
    required this.policyHolderName,
    required this.productName,
    required this.category,
    required this.incidentDescription,
    required this.incidentDate,
    required this.submittedAt,
    required this.claimedAmount,
    required this.coverageAmount,
    required this.status,
    required List<SellerClaimEvidence> evidence,
    required this.blockchainRecord,
    this.aiResult,
    this.decision,
    this.settledAt,
  }) : evidence = List<SellerClaimEvidence>.unmodifiable(evidence);

  final String id;
  final String policyNumber;
  final String policyHolderName;
  final String productName;
  final InsuranceCategory category;
  final String incidentDescription;
  final DateTime incidentDate;
  final DateTime submittedAt;
  final double claimedAmount;
  final double coverageAmount;
  final SellerClaimReviewStatus status;
  final List<SellerClaimEvidence> evidence;
  final BlockchainClaimRecord blockchainRecord;
  final AiVerificationResult? aiResult;
  final SellerClaimDecision? decision;
  final DateTime? settledAt;

  FraudRiskLevel get riskLevel =>
      fraudRiskLevelForScore(aiResult?.fraudRiskScore);

  double get maximumPayable => math.min(claimedAmount, coverageAmount);

  bool get isOpen =>
      status == SellerClaimReviewStatus.underReview ||
      status == SellerClaimReviewStatus.evidenceRequired;

  bool get canBeDecided => status == SellerClaimReviewStatus.underReview;

  bool get canBeSettled => status == SellerClaimReviewStatus.approved;

  bool isPayable(double amount) =>
      amount.isFinite && amount > 0 && amount <= maximumPayable;

  SellerClaim copyWith({
    SellerClaimReviewStatus? status,
    BlockchainClaimRecord? blockchainRecord,
    SellerClaimDecision? decision,
    DateTime? settledAt,
  }) {
    return SellerClaim(
      id: id,
      policyNumber: policyNumber,
      policyHolderName: policyHolderName,
      productName: productName,
      category: category,
      incidentDescription: incidentDescription,
      incidentDate: incidentDate,
      submittedAt: submittedAt,
      claimedAmount: claimedAmount,
      coverageAmount: coverageAmount,
      status: status ?? this.status,
      evidence: evidence,
      blockchainRecord: blockchainRecord ?? this.blockchainRecord,
      aiResult: aiResult,
      decision: decision ?? this.decision,
      settledAt: settledAt ?? this.settledAt,
    );
  }
}
