import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../seller_shared/presentation/widgets/seller_section_card.dart';
import '../../../seller_shared/presentation/widgets/seller_status_badge.dart';

class SellerDistributionItem {
  const SellerDistributionItem({
    required this.label,
    required this.count,
    required this.tone,
  });

  final String label;
  final int count;
  final SellerStatusTone tone;
}

/// Shows how a total is divided between named groups.
class SellerDistributionCard extends StatelessWidget {
  const SellerDistributionCard({
    required this.title,
    required this.items,
    super.key,
  });

  final String title;
  final List<SellerDistributionItem> items;

  @override
  Widget build(BuildContext context) {
    final int total = items.fold<int>(
      0,
      (int sum, SellerDistributionItem item) => sum + item.count,
    );
    return SellerSectionCard(
      title: title,
      child: Padding(
        padding: const EdgeInsets.only(top: 8, bottom: 4),
        child: Column(
          children: <Widget>[
            for (final SellerDistributionItem item in items)
              _DistributionRow(
                item: item,
                share: total == 0 ? 0 : item.count / total,
              ),
          ],
        ),
      ),
    );
  }
}

class _DistributionRow extends StatelessWidget {
  const _DistributionRow({required this.item, required this.share});

  final SellerDistributionItem item;
  final double share;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    item.label,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12.5,
                    ),
                  ),
                ),
                Text(
                  '${item.count}',
                  style: const TextStyle(
                    color: Colors.black87,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            ExcludeSemantics(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: LinearProgressIndicator(
                  value: share,
                  minHeight: 6,
                  color: item.tone.color,
                  backgroundColor: AppColors.blue.withValues(alpha: 0.10),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
