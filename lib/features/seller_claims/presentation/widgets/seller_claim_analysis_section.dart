import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../claims/domain/entities/ai_verification_result.dart';
import '../../../claims/presentation/widgets/fraud_risk_score_gauge.dart';
import '../../../seller_shared/presentation/formatters/seller_formatters.dart';
import '../../../seller_shared/presentation/widgets/seller_section_card.dart';
import '../../../seller_shared/presentation/widgets/seller_state_view.dart';
import '../../domain/entities/seller_claim.dart';
import 'seller_claim_badges.dart';

/// AI score, findings and per-file labels for one claim.
class SellerClaimAnalysisSection extends StatelessWidget {
  const SellerClaimAnalysisSection({required this.claim, super.key});

  final SellerClaim claim;

  @override
  Widget build(BuildContext context) {
    final AiVerificationResult? result = claim.aiResult;
    return Column(
      children: <Widget>[
        if (result == null)
          const SellerMessageView(
            key: Key('seller_claim_analysis_pending'),
            icon: Icons.hourglass_top_rounded,
            title: 'AI analysis pending',
            message:
                'The claim is decided automatically as soon as the score is ready.',
          )
        else ...<Widget>[
          FraudRiskScoreGauge(
            score: result.fraudRiskScore.toDouble(),
            riskLevel: claim.riskLevel,
            analysisCompleted: true,
          ),
          const SizedBox(height: 14),
          SellerSectionCard(
            title: 'AI Findings',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                SellerInfoRow(
                  label: 'Confidence',
                  value: '${result.confidenceScore}%',
                ),
                SellerInfoRow(label: 'Model', value: result.modelVersion),
                SellerBulletList(
                  items: result.detectedIssues.isEmpty
                      ? const <String>['No manipulation was detected.']
                      : result.detectedIssues,
                  icon: result.detectedIssues.isEmpty
                      ? Icons.check_circle_outline_rounded
                      : Icons.warning_amber_rounded,
                  color: result.detectedIssues.isEmpty
                      ? AppColors.success
                      : AppColors.warning,
                ),
                const Padding(
                  padding: EdgeInsets.only(bottom: 8),
                  child: Text(
                    'Low risk is approved, high risk is rejected, and medium risk needs more evidence.',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 11,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 14),
        SellerSectionCard(
          title: 'Evidence',
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Column(
              children: <Widget>[
                for (final SellerClaimEvidence file in claim.evidence)
                  _EvidenceRow(file: file),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _EvidenceRow extends StatelessWidget {
  const _EvidenceRow({required this.file});

  final SellerClaimEvidence file;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: <Widget>[
          const Icon(Icons.image_outlined, color: AppColors.blue, size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  file.fileName,
                  style: const TextStyle(
                    color: Colors.black87,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Uploaded ${SellerFormatters.date(file.uploadedAt)}',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 10.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          SellerEvidenceBadge(classification: file.classification),
        ],
      ),
    );
  }
}
