import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

/// Meaning of a status, kept separate from the colour used to draw it.
enum SellerStatusTone {
  info(AppColors.blue),
  success(AppColors.success),
  warning(AppColors.warning),
  danger(AppColors.danger),
  neutral(AppColors.textSecondary);

  const SellerStatusTone(this.color);

  final Color color;
}

class SellerStatusBadge extends StatelessWidget {
  const SellerStatusBadge({required this.label, required this.tone, super.key});

  final String label;
  final SellerStatusTone tone;

  @override
  Widget build(BuildContext context) {
    final Color accent = tone.color;
    return Container(
      constraints: const BoxConstraints(maxWidth: 124),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: accent.withValues(alpha: 0.34)),
      ),
      child: Text(
        label,
        maxLines: 2,
        textAlign: TextAlign.center,
        style: TextStyle(
          color: accent,
          fontSize: 9.5,
          fontWeight: FontWeight.w800,
          height: 1.1,
        ),
      ),
    );
  }
}
