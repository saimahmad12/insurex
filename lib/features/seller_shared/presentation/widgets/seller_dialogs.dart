import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../application/validators/decision_reason_validator.dart';
import 'seller_status_badge.dart';

Future<bool> showSellerConfirmation(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  SellerStatusTone tone = SellerStatusTone.info,
}) async {
  final bool? confirmed = await showDialog<bool>(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        key: const Key('seller_confirmation_dialog'),
        backgroundColor: AppColors.white,
        title: Text(title, style: _titleStyle),
        content: Text(message, style: _messageStyle),
        actions: <Widget>[
          _CancelButton(onPressed: () => Navigator.of(context).pop(false)),
          TextButton(
            key: const Key('seller_confirm_button'),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(confirmLabel, style: _actionStyle(tone)),
          ),
        ],
      );
    },
  );
  return confirmed ?? false;
}

/// Returns the validated reason, or null when the dialog is dismissed.
Future<String?> showSellerReasonDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  SellerStatusTone tone = SellerStatusTone.info,
}) {
  return showDialog<String>(
    context: context,
    builder: (BuildContext context) => _ReasonDialog(
      title: title,
      message: message,
      confirmLabel: confirmLabel,
      tone: tone,
    ),
  );
}

class _ReasonDialog extends StatefulWidget {
  const _ReasonDialog({
    required this.title,
    required this.message,
    required this.confirmLabel,
    required this.tone,
  });

  final String title;
  final String message;
  final String confirmLabel;
  final SellerStatusTone tone;

  @override
  State<_ReasonDialog> createState() => _ReasonDialogState();
}

class _ReasonDialogState extends State<_ReasonDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _reasonController = TextEditingController();

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      key: const Key('seller_reason_dialog'),
      backgroundColor: AppColors.white,
      scrollable: true,
      title: Text(widget.title, style: _titleStyle),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(widget.message, style: _messageStyle),
            const SizedBox(height: 14),
            TextFormField(
              key: const Key('seller_reason_field'),
              controller: _reasonController,
              validator: DecisionReasonValidator.validate,
              minLines: 3,
              maxLines: 5,
              maxLength: 500,
              cursorColor: AppColors.blue,
              style: const TextStyle(color: Colors.black87, fontSize: 13.5),
              decoration: InputDecoration(
                hintText: 'Write the reason here',
                hintStyle: const TextStyle(color: AppColors.textSecondary),
                counterStyle: const TextStyle(color: AppColors.textSecondary),
                errorStyle: const TextStyle(color: AppColors.danger),
                enabledBorder: _border(AppColors.blue.withValues(alpha: 0.30)),
                focusedBorder: _border(AppColors.blue),
                errorBorder: _border(AppColors.danger),
                focusedErrorBorder: _border(AppColors.danger),
              ),
            ),
          ],
        ),
      ),
      actions: <Widget>[
        _CancelButton(onPressed: () => Navigator.of(context).pop()),
        TextButton(
          key: const Key('seller_reason_submit'),
          onPressed: _submit,
          child: Text(widget.confirmLabel, style: _actionStyle(widget.tone)),
        ),
      ],
    );
  }

  void _submit() {
    if (_formKey.currentState?.validate() ?? false) {
      Navigator.of(context).pop(_reasonController.text.trim());
    }
  }

  static OutlineInputBorder _border(Color color) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: color),
    );
  }
}

class _CancelButton extends StatelessWidget {
  const _CancelButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      key: const Key('seller_dialog_cancel'),
      onPressed: onPressed,
      child: const Text(
        'Cancel',
        style: TextStyle(color: AppColors.textSecondary),
      ),
    );
  }
}

const TextStyle _titleStyle = TextStyle(
  color: Colors.black87,
  fontSize: 18,
  fontWeight: FontWeight.w800,
);

const TextStyle _messageStyle = TextStyle(
  color: AppColors.textSecondary,
  fontSize: 13,
  height: 1.4,
);

TextStyle _actionStyle(SellerStatusTone tone) =>
    TextStyle(color: tone.color, fontWeight: FontWeight.w800);
