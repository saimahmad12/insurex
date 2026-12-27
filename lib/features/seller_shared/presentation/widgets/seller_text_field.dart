import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

class SellerTextField extends StatelessWidget {
  const SellerTextField({
    required this.controller,
    required this.label,
    required this.hintText,
    super.key,
    this.errorText,
    this.helperText,
    this.onChanged,
    this.keyboardType,
    this.maxLines = 1,
    this.enabled = true,
  });

  final TextEditingController controller;
  final String label;
  final String hintText;
  final String? errorText;
  final String? helperText;
  final ValueChanged<String>? onChanged;
  final TextInputType? keyboardType;
  final int maxLines;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      enabled: enabled,
      onChanged: onChanged,
      keyboardType: maxLines > 1 ? TextInputType.multiline : keyboardType,
      textInputAction: maxLines > 1
          ? TextInputAction.newline
          : TextInputAction.next,
      minLines: maxLines > 1 ? 3 : 1,
      maxLines: maxLines,
      cursorColor: AppColors.blue,
      style: const TextStyle(
        color: Colors.black87,
        fontSize: 14,
        fontWeight: FontWeight.w500,
      ),
      decoration: sellerInputDecoration(
        label: label,
        hintText: hintText,
        errorText: errorText,
        helperText: helperText,
      ),
    );
  }
}

class SellerDropdownField<T> extends StatelessWidget {
  const SellerDropdownField({
    required this.label,
    required this.hintText,
    required this.value,
    required this.items,
    required this.itemLabel,
    required this.onChanged,
    this.errorText,
    super.key,
  });

  final String label;
  final String hintText;
  final T? value;
  final List<T> items;
  final String Function(T item) itemLabel;
  final ValueChanged<T?>? onChanged;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<T>(
      initialValue: value,
      isExpanded: true,
      hint: Text(
        hintText,
        style: const TextStyle(color: AppColors.textSecondary),
      ),
      dropdownColor: AppColors.white,
      iconEnabledColor: AppColors.textSecondary,
      style: const TextStyle(
        color: Colors.black87,
        fontSize: 14,
        fontWeight: FontWeight.w500,
      ),
      decoration: sellerInputDecoration(
        label: label,
        hintText: hintText,
        errorText: errorText,
      ),
      items: <DropdownMenuItem<T>>[
        for (final T item in items)
          DropdownMenuItem<T>(value: item, child: Text(itemLabel(item))),
      ],
      onChanged: onChanged,
    );
  }
}

InputDecoration sellerInputDecoration({
  required String label,
  required String hintText,
  String? errorText,
  String? helperText,
}) {
  OutlineInputBorder border(Color color) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(17),
    borderSide: BorderSide(color: color),
  );

  return InputDecoration(
    labelText: label,
    hintText: hintText,
    errorText: errorText,
    helperText: helperText,
    errorMaxLines: 2,
    helperMaxLines: 2,
    alignLabelWithHint: true,
    labelStyle: const TextStyle(color: AppColors.textSecondary),
    floatingLabelStyle: const TextStyle(color: AppColors.blue),
    hintStyle: const TextStyle(color: AppColors.textSecondary),
    helperStyle: const TextStyle(color: AppColors.textSecondary),
    errorStyle: const TextStyle(color: AppColors.danger, fontSize: 11.5),
    filled: true,
    fillColor: AppColors.white.withValues(alpha: 0.60),
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    enabledBorder: border(AppColors.blue.withValues(alpha: 0.26)),
    disabledBorder: border(AppColors.blue.withValues(alpha: 0.12)),
    focusedBorder: border(AppColors.blue),
    errorBorder: border(AppColors.danger),
    focusedErrorBorder: border(AppColors.danger),
  );
}
