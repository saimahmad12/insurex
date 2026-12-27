import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../seller_shared/presentation/widgets/seller_section_card.dart';

class SellerMenuItem {
  const SellerMenuItem({
    required this.name,
    required this.label,
    required this.icon,
    required this.onPressed,
  });

  final String name;
  final String label;
  final IconData icon;
  final VoidCallback onPressed;
}

class SellerMenuCard extends StatelessWidget {
  const SellerMenuCard({required this.title, required this.items, super.key});

  final String title;
  final List<SellerMenuItem> items;

  @override
  Widget build(BuildContext context) {
    return SellerSectionCard(
      title: title,
      child: Material(
        type: MaterialType.transparency,
        child: Column(
          children: <Widget>[
            for (final SellerMenuItem item in items)
              InkWell(
                key: Key('seller_menu_${item.name}'),
                onTap: item.onPressed,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  child: Row(
                    children: <Widget>[
                      Icon(item.icon, color: AppColors.blue, size: 20),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          item.label,
                          style: const TextStyle(
                            color: Colors.black87,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const Icon(
                        Icons.arrow_forward_ios_rounded,
                        color: AppColors.blue,
                        size: 13,
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
