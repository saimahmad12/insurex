import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/glass_action_button.dart';
import '../../../claims/presentation/widgets/claim_blockchain_status_card.dart';
import '../../../seller_shared/presentation/formatters/seller_formatters.dart';
import '../../../seller_shared/presentation/widgets/seller_action_button.dart';
import '../../../seller_shared/presentation/widgets/seller_dialogs.dart';
import '../../../seller_shared/presentation/widgets/seller_record_page.dart';
import '../../../seller_shared/presentation/widgets/seller_section_card.dart';
import '../../../seller_shared/presentation/widgets/seller_status_badge.dart';
import '../../application/controllers/seller_claim_review_controller.dart';
import '../../domain/entities/seller_claim.dart';
import '../widgets/seller_claim_analysis_section.dart';
import '../widgets/seller_claim_approval_dialog.dart';
import '../widgets/seller_claim_badges.dart';

class SellerClaimReviewPage extends StatelessWidget {
  const SellerClaimReviewPage({
    required this.controller,
    required this.onBack,
    required this.onDecisionSaved,
    required this.onCopyTransactionHash,
    super.key,
  });

  final SellerClaimReviewController controller;
  final VoidCallback onBack;
  final ValueChanged<String> onDecisionSaved;
  final ValueChanged<String> onCopyTransactionHash;

  @override
  Widget build(BuildContext context) {
    return SellerRecordPage<SellerClaim>(
      controller: controller,
      title: 'Review Claim',
      onBack: onBack,
      notFoundMessage: 'This claim is no longer available.',
      contentBuilder: _buildContent,
    );
  }

  List<Widget> _buildContent(BuildContext context, SellerClaim claim) {
    const SizedBox gap = SizedBox(height: 14);
    final SellerClaimDecision? decision = claim.decision;
    return <Widget>[
      SellerSectionCard(
        title: claim.policyHolderName,
        action: SellerClaimStatusBadge(status: claim.status),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            SellerInfoRow(label: 'Claim', value: claim.id),
            SellerInfoRow(label: 'Policy', value: claim.policyNumber),
            SellerInfoRow(label: 'Product', value: claim.productName),
            SellerInfoRow(
              label: 'Claimed amount',
              value: SellerFormatters.currency(claim.claimedAmount),
            ),
            SellerInfoRow(
              label: 'Policy coverage',
              value: SellerFormatters.currency(claim.coverageAmount),
            ),
          ],
        ),
      ),
      gap,
      SellerSectionCard(
        title: 'Incident',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            SellerInfoRow(
              label: 'Incident date',
              value: SellerFormatters.date(claim.incidentDate),
            ),
            SellerInfoRow(
              label: 'Submitted',
              value: SellerFormatters.date(claim.submittedAt),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                claim.incidentDescription,
                style: const TextStyle(
                  color: Colors.black87,
                  fontSize: 12.5,
                  height: 1.4,
                ),
              ),
            ),
          ],
        ),
      ),
      gap,
      SellerClaimAnalysisSection(claim: claim),
      gap,
      ClaimBlockchainStatusCard(
        record: claim.blockchainRecord,
        onCopyTransactionHash: onCopyTransactionHash,
      ),
      if (decision != null) ...<Widget>[
        gap,
        SellerSectionCard(
          title: 'Latest Decision',
          child: Column(
            children: <Widget>[
              if (decision.approvedAmount != null)
                SellerInfoRow(
                  label: 'Approved amount',
                  value: SellerFormatters.currency(decision.approvedAmount!),
                ),
              SellerInfoRow(
                label: 'Date',
                value: SellerFormatters.date(decision.decidedAt),
              ),
              SellerInfoRow(label: 'Reason', value: decision.reason),
              if (claim.settledAt != null)
                SellerInfoRow(
                  label: 'Settled',
                  value: SellerFormatters.date(claim.settledAt!),
                ),
            ],
          ),
        ),
      ],
      ..._buildActions(context, claim),
    ];
  }

  List<Widget> _buildActions(BuildContext context, SellerClaim claim) {
    final bool isBusy = controller.isSubmitting;
    return <Widget>[
      if (claim.status == SellerClaimReviewStatus.evidenceRequired)
        const Padding(
          padding: EdgeInsets.only(top: 18),
          child: Text(
            'Waiting for the customer to upload more evidence.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
          ),
        ),
      if (claim.canBeDecided) ...<Widget>[
        const SizedBox(height: 20),
        GlassActionButton(
          key: const Key('seller_claim_approve'),
          label: 'Approve Claim',
          onPressed: isBusy ? null : () => _approve(context, claim),
        ),
        const SizedBox(height: 12),
        SellerActionButton(
          key: const Key('seller_claim_request_evidence'),
          label: 'Request Evidence',
          icon: Icons.add_a_photo_outlined,
          tone: SellerStatusTone.warning,
          onPressed: isBusy ? null : () => _requestEvidence(context),
        ),
        const SizedBox(height: 12),
        SellerActionButton(
          key: const Key('seller_claim_reject'),
          label: 'Reject Claim',
          icon: Icons.cancel_outlined,
          tone: SellerStatusTone.danger,
          onPressed: isBusy ? null : () => _reject(context),
        ),
      ],
      if (claim.canBeSettled) ...<Widget>[
        const SizedBox(height: 20),
        GlassActionButton(
          key: const Key('seller_claim_settle'),
          label: 'Settle Claim',
          onPressed: isBusy ? null : () => _settle(context, claim),
        ),
      ],
    ];
  }

  Future<void> _approve(BuildContext context, SellerClaim claim) async {
    final SellerClaimApproval? approval = await showSellerClaimApprovalDialog(
      context,
      claim: claim,
    );
    if (approval != null &&
        await controller.approve(
          amount: approval.amount,
          reason: approval.reason,
        )) {
      onDecisionSaved('Claim approved.');
    }
  }

  Future<void> _reject(BuildContext context) async {
    final String? reason = await showSellerReasonDialog(
      context,
      title: 'Reject claim',
      message: 'The customer will see this reason.',
      confirmLabel: 'Reject',
      tone: SellerStatusTone.danger,
    );
    if (reason != null && await controller.reject(reason)) {
      onDecisionSaved('Claim rejected.');
    }
  }

  Future<void> _requestEvidence(BuildContext context) async {
    final String? reason = await showSellerReasonDialog(
      context,
      title: 'Request evidence',
      message: 'Tell the customer which photos or documents are needed.',
      confirmLabel: 'Send Request',
      tone: SellerStatusTone.warning,
    );
    if (reason != null && await controller.requestEvidence(reason)) {
      onDecisionSaved('Evidence request sent.');
    }
  }

  Future<void> _settle(BuildContext context, SellerClaim claim) async {
    final double amount =
        claim.decision?.approvedAmount ?? claim.maximumPayable;
    final bool confirmed = await showSellerConfirmation(
      context,
      title: 'Settle claim?',
      message:
          'Confirm that ${SellerFormatters.currency(amount)} will be paid to ${claim.policyHolderName}. This cannot be undone.',
      confirmLabel: 'Settle',
      tone: SellerStatusTone.success,
    );
    if (confirmed && await controller.settle()) {
      onDecisionSaved('Claim settled.');
    }
  }
}
