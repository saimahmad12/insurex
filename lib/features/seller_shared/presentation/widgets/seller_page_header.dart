import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

class SellerPageHeader extends StatelessWidget {
  const SellerPageHeader({
    required this.title,
    this.subtitle,
    this.onBack,
    this.action,
    super.key,
  });

  final String title;
  final String? subtitle;
  final VoidCallback? onBack;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        if (onBack != null) ...<Widget>[
          SellerHeaderButton(
            key: const Key('seller_page_back'),
            tooltip: 'Back',
            icon: Icons.arrow_back_ios_new_rounded,
            onPressed: onBack,
          ),
          const SizedBox(width: 12),
        ],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                title,
                style: const TextStyle(
                  color: Colors.black87,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
              if (subtitle != null) ...<Widget>[
                const SizedBox(height: 3),
                Text(
                  subtitle!,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11.5,
                  ),
                ),
              ],
            ],
          ),
        ),
        if (action != null) ...<Widget>[const SizedBox(width: 8), action!],
      ],
    );
  }
}

class SellerHeaderButton extends StatelessWidget {
  const SellerHeaderButton({
    required this.tooltip,
    required this.icon,
    required this.onPressed,
    super.key,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      visualDensity: VisualDensity.compact,
      constraints: const BoxConstraints.tightFor(width: 40, height: 40),
      padding: EdgeInsets.zero,
      style: IconButton.styleFrom(
        backgroundColor: AppColors.blue.withValues(alpha: 0.08),
        side: BorderSide(color: AppColors.blue.withValues(alpha: 0.22)),
      ),
      icon: Icon(
        icon,
        color: onPressed == null ? AppColors.textSecondary : AppColors.blue,
        size: 20,
      ),
    );
  }
}
