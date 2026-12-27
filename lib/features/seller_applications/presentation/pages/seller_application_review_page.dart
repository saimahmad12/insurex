import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/glass_action_button.dart';
import '../../../auth/presentation/widgets/seller_auth_form_fields.dart';
import '../../../seller_shared/presentation/formatters/seller_formatters.dart';
import '../../../seller_shared/presentation/widgets/seller_action_button.dart';
import '../../../seller_shared/presentation/widgets/seller_dialogs.dart';
import '../../../seller_shared/presentation/widgets/seller_record_page.dart';
import '../../../seller_shared/presentation/widgets/seller_section_card.dart';
import '../../../seller_shared/presentation/widgets/seller_status_badge.dart';
import '../../application/controllers/seller_application_review_controller.dart';
import '../../domain/entities/seller_application.dart';
import '../widgets/seller_application_status_badge.dart';

class SellerApplicationReviewPage extends StatelessWidget {
  const SellerApplicationReviewPage({
    required this.controller,
    required this.onBack,
    required this.onDecisionSaved,
    super.key,
  });

  final SellerApplicationReviewController controller;
  final VoidCallback onBack;
  final ValueChanged<String> onDecisionSaved;

  @override
  Widget build(BuildContext context) {
    return SellerRecordPage<SellerApplication>(
      controller: controller,
      title: 'Review Application',
      onBack: onBack,
      notFoundMessage: 'This application is no longer available.',
      contentBuilder: _buildContent,
    );
  }

  List<Widget> _buildContent(
    BuildContext context,
    SellerApplication application,
  ) {
    const SizedBox gap = SizedBox(height: 14);
    return <Widget>[
      SellerSectionCard(
        title: application.applicantName,
        action: SellerApplicationStatusBadge(status: application.status),
        child: Column(
          children: <Widget>[
            SellerInfoRow(label: 'Reference', value: application.id),
            SellerInfoRow(
              label: 'Submitted',
              value: SellerFormatters.date(application.submittedAt),
            ),
            SellerInfoRow(label: 'Email', value: application.applicantEmail),
            SellerInfoRow(label: 'Phone', value: application.applicantPhone),
            SellerInfoRow(label: 'City', value: application.applicantCity),
            SellerInfoRow(
              label: 'CNIC',
              value: application.maskedIdentityNumber,
            ),
          ],
        ),
      ),
      gap,
      SellerSectionCard(
        title: 'Requested Policy',
        child: Column(
          children: <Widget>[
            SellerInfoRow(label: 'Product', value: application.productName),
            SellerInfoRow(label: 'Category', value: application.category.label),
            SellerInfoRow(
              label: 'Yearly premium',
              value: SellerFormatters.currency(application.annualPremium),
            ),
            SellerInfoRow(
              label: 'Coverage',
              value: SellerFormatters.currency(application.coverageAmount),
            ),
            SellerInfoRow(
              label: 'Duration',
              value: SellerFormatters.duration(application.durationMonths),
            ),
          ],
        ),
      ),
      gap,
      SellerSectionCard(
        title: 'Checks',
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            children: <Widget>[
              _CheckRow(
                label: 'Identity verification',
                passed: application.isIdentityVerified,
              ),
              _CheckRow(
                label: 'Premium payment',
                passed: application.isPremiumPaid,
              ),
              for (final SellerApplicationDocument document
                  in application.documents)
                _CheckRow(label: document.name, passed: document.isVerified),
            ],
          ),
        ),
      ),
      if (application.decidedAt != null) ...<Widget>[
        gap,
        SellerSectionCard(
          title: 'Latest Decision',
          child: Column(
            children: <Widget>[
              SellerInfoRow(
                label: 'Date',
                value: SellerFormatters.date(application.decidedAt!),
              ),
              if (application.decisionReason != null)
                SellerInfoRow(
                  label: 'Reason',
                  value: application.decisionReason!,
                ),
            ],
          ),
        ),
      ],
      if (application.isOpen) ..._buildActions(context, application),
    ];
  }

  List<Widget> _buildActions(
    BuildContext context,
    SellerApplication application,
  ) {
    final bool isBusy = controller.isSubmitting;
    return <Widget>[
      const SizedBox(height: 20),
      if (application.approvalBlockers.isNotEmpty)
        SellerBulletList(
          key: const Key('seller_application_blockers'),
          items: application.approvalBlockers,
          icon: Icons.info_outline_rounded,
          color: AppColors.warning,
        ),
      GlassActionButton(
        key: const Key('seller_application_approve'),
        label: 'Approve Application',
        onPressed: isBusy || !application.canBeApproved
            ? null
            : () => _approve(context, application),
      ),
      if (application.canRequestDocuments) ...<Widget>[
        const SizedBox(height: 12),
        SellerActionButton(
          key: const Key('seller_application_request_documents'),
          label: 'Request Documents',
          icon: Icons.upload_file_outlined,
          tone: SellerStatusTone.warning,
          onPressed: isBusy ? null : () => _requestDocuments(context),
        ),
      ],
      const SizedBox(height: 12),
      SellerActionButton(
        key: const Key('seller_application_reject'),
        label: 'Reject Application',
        icon: Icons.cancel_outlined,
        tone: SellerStatusTone.danger,
        onPressed: isBusy ? null : () => _reject(context),
      ),
    ];
  }

  Future<void> _approve(
    BuildContext context,
    SellerApplication application,
  ) async {
    final bool confirmed = await showSellerConfirmation(
      context,
      title: 'Approve application?',
      message:
          'A ${application.productName} policy will be issued to ${application.applicantName}.',
      confirmLabel: 'Approve',
      tone: SellerStatusTone.success,
    );
    if (confirmed && await controller.approve()) {
      onDecisionSaved('Application approved.');
    }
  }

  Future<void> _requestDocuments(BuildContext context) async {
    final String? reason = await showSellerReasonDialog(
      context,
      title: 'Request documents',
      message: 'Tell the applicant which documents are needed.',
      confirmLabel: 'Send Request',
      tone: SellerStatusTone.warning,
    );
    if (reason != null && await controller.requestDocuments(reason)) {
      onDecisionSaved('Document request sent.');
    }
  }

  Future<void> _reject(BuildContext context) async {
    final String? reason = await showSellerReasonDialog(
      context,
      title: 'Reject application',
      message: 'The applicant will see this reason.',
      confirmLabel: 'Reject',
      tone: SellerStatusTone.danger,
    );
    if (reason != null && await controller.reject(reason)) {
      onDecisionSaved('Application rejected.');
    }
  }
}

class _CheckRow extends StatelessWidget {
  const _CheckRow({required this.label, required this.passed});

  final String label;
  final bool passed;

  @override
  Widget build(BuildContext context) {
    final SellerStatusTone tone = passed
        ? SellerStatusTone.success
        : SellerStatusTone.warning;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: <Widget>[
          Icon(
            passed ? Icons.check_circle_rounded : Icons.pending_outlined,
            color: tone.color,
            size: 18,
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(color: Colors.black87, fontSize: 12.5),
            ),
          ),
          Text(
            passed ? 'Verified' : 'Pending',
            style: TextStyle(
              color: tone.color,
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
