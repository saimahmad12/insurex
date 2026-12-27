import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import 'seller_status_badge.dart';

/// Outlined action used alongside the primary glass button.
class SellerActionButton extends StatelessWidget {
  const SellerActionButton({
    required this.label,
    required this.icon,
    required this.onPressed,
    this.tone = SellerStatusTone.info,
    super.key,
  });

  final String label;
  final IconData icon;
  final VoidCallback? onPressed;
  final SellerStatusTone tone;

  @override
  Widget build(BuildContext context) {
    final Color color = onPressed == null
        ? AppColors.textSecondary
        : tone.color;
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: OutlinedButton.icon(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: color,
          backgroundColor: color.withValues(alpha: 0.05),
          side: BorderSide(color: color.withValues(alpha: 0.40)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
        icon: Icon(icon, color: color, size: 19),
        label: Text(
          label,
          style: TextStyle(
            color: color,
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
