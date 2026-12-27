import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

class SellerSearchField extends StatelessWidget {
  const SellerSearchField({
    required this.hintText,
    required this.initialValue,
    required this.onChanged,
    super.key,
  });

  final String hintText;
  final String initialValue;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      key: const Key('seller_search_field'),
      initialValue: initialValue,
      onChanged: onChanged,
      textInputAction: TextInputAction.search,
      cursorColor: AppColors.blue,
      style: const TextStyle(color: Colors.black87, fontSize: 14),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: const TextStyle(
          color: AppColors.textSecondary,
          fontSize: 13,
        ),
        prefixIcon: const Icon(
          Icons.search_rounded,
          color: AppColors.textSecondary,
          size: 21,
        ),
        filled: true,
        fillColor: AppColors.blue.withValues(alpha: 0.04),
        contentPadding: const EdgeInsets.symmetric(vertical: 14),
        enabledBorder: _border(AppColors.blue.withValues(alpha: 0.24)),
        focusedBorder: _border(AppColors.blue.withValues(alpha: 0.88)),
      ),
    );
  }

  static OutlineInputBorder _border(Color color) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(17),
      borderSide: BorderSide(color: color),
    );
  }
}
