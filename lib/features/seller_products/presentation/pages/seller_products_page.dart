import 'package:flutter/material.dart';

import '../../../auth/presentation/widgets/seller_auth_form_fields.dart';
import '../../../seller_shared/presentation/formatters/insurance_category_icon.dart';
import '../../../seller_shared/presentation/formatters/seller_formatters.dart';
import '../../../seller_shared/presentation/widgets/seller_list_page.dart';
import '../../../seller_shared/presentation/widgets/seller_page_header.dart';
import '../../../seller_shared/presentation/widgets/seller_record_card.dart';
import '../../application/controllers/seller_products_controller.dart';
import '../../domain/entities/seller_product.dart';
import '../widgets/seller_product_status_badge.dart';

class SellerProductsPage extends StatelessWidget {
  const SellerProductsPage({
    required this.controller,
    required this.onAddProduct,
    required this.onProductPressed,
    super.key,
  });

  final SellerProductsController controller;
  final VoidCallback onAddProduct;
  final ValueChanged<SellerProduct> onProductPressed;

  @override
  Widget build(BuildContext context) {
    return SellerListPage<SellerProduct, SellerProductFilter>(
      controller: controller,
      title: 'Products',
      subtitle: 'Insurance policies you offer to customers',
      searchHint: 'Search by product or category',
      filters: SellerProductFilter.values,
      filterLabelOf: (SellerProductFilter filter) => switch (filter) {
        SellerProductFilter.all => 'All',
        SellerProductFilter.active => 'Active',
        SellerProductFilter.inactive => 'Inactive',
      },
      emptyIcon: Icons.inventory_2_outlined,
      emptyTitle: 'No products found',
      emptyMessage: 'Add a product so customers can apply for it.',
      headerAction: SellerHeaderButton(
        key: const Key('seller_add_product'),
        tooltip: 'Add product',
        icon: Icons.add_rounded,
        onPressed: onAddProduct,
      ),
      itemBuilder: (BuildContext context, SellerProduct product) {
        return SellerRecordCard(
          key: Key('seller_product_${product.id}'),
          icon: product.category.icon,
          title: product.name,
          subtitle: '${product.category.label} insurance',
          badge: SellerProductStatusBadge(status: product.status),
          details: <String, String>{
            'Yearly premium': SellerFormatters.currency(product.annualPremium),
            'Coverage': SellerFormatters.compactCurrency(
              product.coverageAmount,
            ),
            'Policies': SellerFormatters.number(product.activePolicyCount),
          },
          onPressed: () => onProductPressed(product),
        );
      },
    );
  }
}
