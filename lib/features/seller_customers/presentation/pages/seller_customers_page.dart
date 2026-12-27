import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../seller_shared/presentation/formatters/seller_formatters.dart';
import '../../../seller_shared/presentation/widgets/seller_list_page.dart';
import '../../../seller_shared/presentation/widgets/seller_record_card.dart';
import '../../../seller_shared/presentation/widgets/seller_status_badge.dart';
import '../../application/controllers/seller_customers_controller.dart';
import '../../domain/entities/seller_customer.dart';

class SellerCustomersPage extends StatelessWidget {
  const SellerCustomersPage({
    required this.controller,
    required this.onBack,
    required this.onCustomerPressed,
    super.key,
  });

  final SellerCustomersController controller;
  final VoidCallback onBack;
  final ValueChanged<SellerCustomer> onCustomerPressed;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: SellerListPage<SellerCustomer, SellerCustomerFilter>(
        controller: controller,
        title: 'Customers',
        subtitle: 'People insured by your company',
        searchHint: 'Search by name, city or policy number',
        onBack: onBack,
        filters: SellerCustomerFilter.values,
        filterLabelOf: (SellerCustomerFilter filter) => switch (filter) {
          SellerCustomerFilter.all => 'All',
          SellerCustomerFilter.active => 'Active',
          SellerCustomerFilter.inactive => 'Inactive',
        },
        emptyIcon: Icons.groups_outlined,
        emptyTitle: 'No customers found',
        emptyMessage: 'Customers appear here after their policy is issued.',
        itemBuilder: (BuildContext context, SellerCustomer customer) {
          return SellerRecordCard(
            key: Key('seller_customer_${customer.id}'),
            icon: Icons.person_outline_rounded,
            title: customer.fullName,
            subtitle: customer.city,
            badge: customer.hasActivePolicy
                ? const SellerStatusBadge(
                    label: 'Active',
                    tone: SellerStatusTone.success,
                  )
                : const SellerStatusBadge(
                    label: 'Inactive',
                    tone: SellerStatusTone.neutral,
                  ),
            details: <String, String>{
              'Active policies': SellerFormatters.number(
                customer.activePolicies.length,
              ),
              'Yearly premium': SellerFormatters.currency(
                customer.activePremium,
              ),
            },
            onPressed: () => onCustomerPressed(customer),
          );
        },
      ),
    );
  }
}
