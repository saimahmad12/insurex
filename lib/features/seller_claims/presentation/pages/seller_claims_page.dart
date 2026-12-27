import 'package:flutter/material.dart';

import '../../../claims/presentation/widgets/claim_formatters.dart';
import '../../../seller_shared/presentation/formatters/insurance_category_icon.dart';
import '../../../seller_shared/presentation/formatters/seller_formatters.dart';
import '../../../seller_shared/presentation/widgets/seller_list_page.dart';
import '../../../seller_shared/presentation/widgets/seller_record_card.dart';
import '../../application/controllers/seller_claims_controller.dart';
import '../../domain/entities/seller_claim.dart';
import '../widgets/seller_claim_badges.dart';

class SellerClaimsPage extends StatelessWidget {
  const SellerClaimsPage({
    required this.controller,
    required this.onClaimPressed,
    super.key,
  });

  final SellerClaimsController controller;
  final ValueChanged<SellerClaim> onClaimPressed;

  @override
  Widget build(BuildContext context) {
    return SellerListPage<SellerClaim, SellerClaimFilter>(
      controller: controller,
      title: 'Claims',
      subtitle: 'High-risk claims are shown first',
      searchHint: 'Search by claim, customer or policy',
      filters: SellerClaimFilter.values,
      filterLabelOf: (SellerClaimFilter filter) => switch (filter) {
        SellerClaimFilter.open => 'Open',
        SellerClaimFilter.highRisk => 'High Risk',
        SellerClaimFilter.toSettle => 'To Settle',
        SellerClaimFilter.rejected => 'Rejected',
        SellerClaimFilter.settled => 'Settled',
        SellerClaimFilter.all => 'All',
      },
      emptyIcon: Icons.fact_check_outlined,
      emptyTitle: 'No claims found',
      emptyMessage: 'Claims with this status will appear here.',
      itemBuilder: (BuildContext context, SellerClaim claim) {
        return SellerRecordCard(
          key: Key('seller_claim_${claim.id}'),
          icon: claim.category.icon,
          title: claim.policyHolderName,
          subtitle: '${claim.id}  •  ${claim.productName}',
          badge: SellerClaimStatusBadge(status: claim.status),
          details: <String, String>{
            'Claimed': SellerFormatters.currency(claim.claimedAmount),
            'AI risk': ClaimFormatters.fraudRiskLevel(claim.riskLevel),
            'Submitted': SellerFormatters.date(claim.submittedAt),
          },
          onPressed: () => onClaimPressed(claim),
        );
      },
    );
  }
}
