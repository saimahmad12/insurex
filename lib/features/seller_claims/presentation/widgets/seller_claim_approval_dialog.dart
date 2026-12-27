import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../claims/domain/entities/fraud_risk_level.dart';
import '../../../seller_shared/application/validators/decision_reason_validator.dart';
import '../../../seller_shared/presentation/formatters/seller_formatters.dart';
import '../../../seller_shared/presentation/widgets/seller_state_view.dart';
import '../../../seller_shared/presentation/widgets/seller_text_field.dart';
import '../../domain/entities/seller_claim.dart';

typedef SellerClaimApproval = ({double amount, String reason});

Future<SellerClaimApproval?> showSellerClaimApprovalDialog(
  BuildContext context, {
  required SellerClaim claim,
}) {
  return showDialog<SellerClaimApproval>(
    context: context,
    builder: (BuildContext context) => _ApprovalDialog(claim: claim),
  );
}

class _ApprovalDialog extends StatefulWidget {
  const _ApprovalDialog({required this.claim});

  final SellerClaim claim;

  @override
  State<_ApprovalDialog> createState() => _ApprovalDialogState();
}

class _ApprovalDialogState extends State<_ApprovalDialog> {
  late final TextEditingController _amountController = TextEditingController(
    text: widget.claim.maximumPayable.toStringAsFixed(0),
  );
  final TextEditingController _reasonController = TextEditingController();
  String? _amountError;
  String? _reasonError;

  @override
  void dispose() {
    _amountController.dispose();
    _reasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final SellerClaim claim = widget.claim;
    return AlertDialog(
      key: const Key('seller_claim_approval_dialog'),
      backgroundColor: AppColors.white,
      scrollable: true,
      title: const Text(
        'Approve claim',
        style: TextStyle(
          color: Colors.black87,
          fontSize: 18,
          fontWeight: FontWeight.w800,
        ),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (claim.riskLevel != FraudRiskLevel.low) ...<Widget>[
            SellerInlineError(
              message: claim.riskLevel == FraudRiskLevel.pending
                  ? 'AI analysis is not available. Check the evidence manually.'
                  : 'The AI flagged this claim. Check the evidence carefully.',
            ),
            const SizedBox(height: 14),
          ],
          SellerTextField(
            key: const Key('seller_claim_amount_field'),
            controller: _amountController,
            label: 'Approved amount (PKR)',
            hintText: 'Amount to pay',
            helperText:
                'Maximum ${SellerFormatters.currency(claim.maximumPayable)}',
            errorText: _amountError,
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 14),
          SellerTextField(
            key: const Key('seller_claim_reason_field'),
            controller: _reasonController,
            label: 'Reason',
            hintText: 'Why is this claim approved?',
            errorText: _reasonError,
            maxLines: 5,
          ),
        ],
      ),
      actions: <Widget>[
        TextButton(
          key: const Key('seller_dialog_cancel'),
          onPressed: () => Navigator.of(context).pop(),
          child: const Text(
            'Cancel',
            style: TextStyle(color: AppColors.textSecondary),
          ),
        ),
        TextButton(
          key: const Key('seller_claim_approval_submit'),
          onPressed: _submit,
          child: const Text(
            'Approve',
            style: TextStyle(
              color: AppColors.success,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }

  void _submit() {
    final double? amount = double.tryParse(
      _amountController.text.replaceAll(',', '').trim(),
    );
    final bool isPayable = amount != null && widget.claim.isPayable(amount);
    setState(() {
      _amountError = isPayable
          ? null
          : 'Enter an amount up to ${SellerFormatters.currency(widget.claim.maximumPayable)}.';
      _reasonError = DecisionReasonValidator.validate(_reasonController.text);
    });
    if (isPayable && _reasonError == null) {
      Navigator.of(
        context,
      ).pop((amount: amount, reason: _reasonController.text.trim()));
    }
  }
}
