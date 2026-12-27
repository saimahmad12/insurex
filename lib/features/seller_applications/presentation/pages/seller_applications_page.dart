import 'package:flutter/material.dart';

import '../../../seller_shared/presentation/formatters/insurance_category_icon.dart';
import '../../../seller_shared/presentation/formatters/seller_formatters.dart';
import '../../../seller_shared/presentation/widgets/seller_list_page.dart';
import '../../../seller_shared/presentation/widgets/seller_record_card.dart';
import '../../application/controllers/seller_applications_controller.dart';
import '../../domain/entities/seller_application.dart';
import '../widgets/seller_application_status_badge.dart';

class SellerApplicationsPage extends StatelessWidget {
  const SellerApplicationsPage({
    required this.controller,
    required this.onApplicationPressed,
    super.key,
  });

  final SellerApplicationsController controller;
  final ValueChanged<SellerApplication> onApplicationPressed;

  @override
  Widget build(BuildContext context) {
    return SellerListPage<SellerApplication, SellerApplicationFilter>(
      controller: controller,
      title: 'Applications',
      subtitle: 'Review customers who applied for a policy',
      searchHint: 'Search by applicant, product or reference',
      filters: SellerApplicationFilter.values,
      filterLabelOf: (SellerApplicationFilter filter) => switch (filter) {
        SellerApplicationFilter.awaitingReview => 'Awaiting',
        SellerApplicationFilter.documentsRequired => 'Documents',
        SellerApplicationFilter.approved => 'Approved',
        SellerApplicationFilter.rejected => 'Rejected',
        SellerApplicationFilter.all => 'All',
      },
      emptyIcon: Icons.assignment_outlined,
      emptyTitle: 'No applications found',
      emptyMessage: 'Applications with this status will appear here.',
      itemBuilder: (BuildContext context, SellerApplication application) {
        return SellerRecordCard(
          key: Key('seller_application_${application.id}'),
          icon: application.category.icon,
          title: application.applicantName,
          subtitle: application.productName,
          badge: SellerApplicationStatusBadge(status: application.status),
          details: <String, String>{
            'Reference': application.id,
            'Premium': SellerFormatters.currency(application.annualPremium),
            'Submitted': SellerFormatters.date(application.submittedAt),
          },
          onPressed: () => onApplicationPressed(application),
        );
      },
    );
  }
}
