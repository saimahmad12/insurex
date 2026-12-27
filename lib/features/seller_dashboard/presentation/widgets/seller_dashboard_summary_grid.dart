import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/glass_container.dart';
import '../../../seller_shared/presentation/formatters/seller_formatters.dart';
import '../../domain/entities/seller_dashboard.dart';

enum SellerSummaryMetric {
  activeProducts,
  pendingApplications,
  activePolicies,
  openClaims,
  premiumCollected,
  pendingSettlements,
}

class SellerDashboardSummaryGrid extends StatelessWidget {
  const SellerDashboardSummaryGrid({
    required this.summary,
    this.onMetricPressed,
    super.key,
  });

  final SellerDashboardSummary summary;
  final ValueChanged<SellerSummaryMetric>? onMetricPressed;

  @override
  Widget build(BuildContext context) {
    final List<_SummaryItem> items = <_SummaryItem>[
      _SummaryItem(
        keyName: 'active_products',
        metric: SellerSummaryMetric.activeProducts,
        label: 'Active Products',
        value: SellerFormatters.number(summary.activeProducts),
        icon: Icons.inventory_2_outlined,
      ),
      _SummaryItem(
        keyName: 'pending_applications',
        metric: SellerSummaryMetric.pendingApplications,
        label: 'Pending Applications',
        value: SellerFormatters.number(summary.pendingApplications),
        icon: Icons.assignment_late_outlined,
      ),
      _SummaryItem(
        keyName: 'active_policies',
        metric: SellerSummaryMetric.activePolicies,
        label: 'Active Policies',
        value: SellerFormatters.number(summary.activePolicies),
        icon: Icons.verified_user_outlined,
      ),
      _SummaryItem(
        keyName: 'open_claims',
        metric: SellerSummaryMetric.openClaims,
        label: 'Open Claims',
        value: SellerFormatters.number(summary.openClaims),
        icon: Icons.fact_check_outlined,
      ),
      _SummaryItem(
        keyName: 'premium_collected',
        metric: SellerSummaryMetric.premiumCollected,
        label: 'Premium Collected',
        value: SellerFormatters.currency(summary.premiumCollected),
        icon: Icons.account_balance_wallet_outlined,
      ),
      _SummaryItem(
        keyName: 'pending_settlements',
        metric: SellerSummaryMetric.pendingSettlements,
        label: 'Pending Settlements',
        value: SellerFormatters.currency(summary.pendingSettlements),
        icon: Icons.payments_outlined,
      ),
    ];

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        const double spacing = 12;
        final int columns = constraints.maxWidth < 280 ? 1 : 2;
        final double itemWidth =
            (constraints.maxWidth - spacing * (columns - 1)) / columns;
        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: items
              .map(
                (_SummaryItem item) => SizedBox(
                  width: itemWidth,
                  child: _SummaryCard(
                    item: item,
                    onPressed: onMetricPressed == null
                        ? null
                        : () => onMetricPressed!(item.metric),
                  ),
                ),
              )
              .toList(),
        );
      },
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.item, required this.onPressed});

  final _SummaryItem item;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: onPressed != null,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onPressed,
        child: GlassContainer(
          padding: const EdgeInsets.all(15),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 106),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Icon(item.icon, color: AppColors.blue, size: 23),
                const SizedBox(height: 13),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    item.value,
                    key: Key('seller_summary_${item.keyName}'),
                    style: const TextStyle(
                      color: Colors.black87,
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  item.label,
                  maxLines: 2,
                  style: TextStyle(
                    color: AppColors.textSecondary.withValues(alpha: 0.76),
                    fontSize: 10.5,
                    height: 1.2,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SummaryItem {
  const _SummaryItem({
    required this.keyName,
    required this.metric,
    required this.label,
    required this.value,
    required this.icon,
  });

  final String keyName;
  final SellerSummaryMetric metric;
  final String label;
  final String value;
  final IconData icon;
}
