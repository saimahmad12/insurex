import 'package:flutter/material.dart';

import '../../../claims/domain/entities/ai_verification_result.dart';
import '../../../seller_shared/presentation/widgets/seller_status_badge.dart';
import '../../domain/entities/seller_claim.dart';

class SellerClaimStatusBadge extends StatelessWidget {
  const SellerClaimStatusBadge({required this.status, super.key});

  final SellerClaimReviewStatus status;

  @override
  Widget build(BuildContext context) {
    final (String label, SellerStatusTone tone) = switch (status) {
      SellerClaimReviewStatus.underReview => (
        'Under Review',
        SellerStatusTone.info,
      ),
      SellerClaimReviewStatus.evidenceRequired => (
        'Evidence Required',
        SellerStatusTone.warning,
      ),
      SellerClaimReviewStatus.approved => (
        'Ready to Settle',
        SellerStatusTone.success,
      ),
      SellerClaimReviewStatus.rejected => ('Rejected', SellerStatusTone.danger),
      SellerClaimReviewStatus.settled => ('Settled', SellerStatusTone.neutral),
    };
    return SellerStatusBadge(label: label, tone: tone);
  }
}

/// Companies see the exact AI label; customers only see a softened one.
class SellerEvidenceBadge extends StatelessWidget {
  const SellerEvidenceBadge({required this.classification, super.key});

  final EvidenceClassification? classification;

  @override
  Widget build(BuildContext context) {
    final (String label, SellerStatusTone tone) = switch (classification) {
      EvidenceClassification.authentic => (
        'Original',
        SellerStatusTone.success,
      ),
      EvidenceClassification.manipulated => ('Edited', SellerStatusTone.danger),
      EvidenceClassification.aiGenerated => (
        'AI Generated',
        SellerStatusTone.danger,
      ),
      EvidenceClassification.inconclusive => (
        'Inconclusive',
        SellerStatusTone.warning,
      ),
      null => ('Not Analysed', SellerStatusTone.neutral),
    };
    return SellerStatusBadge(label: label, tone: tone);
  }
}
