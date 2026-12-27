import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/glass_action_button.dart';
import '../../../auth/presentation/widgets/seller_auth_form_fields.dart';
import '../../../seller_shared/presentation/formatters/seller_formatters.dart';
import '../../../seller_shared/presentation/widgets/seller_action_button.dart';
import '../../../seller_shared/presentation/widgets/seller_dialogs.dart';
import '../../../seller_shared/presentation/widgets/seller_record_page.dart';
import '../../../seller_shared/presentation/widgets/seller_section_card.dart';
import '../../../seller_shared/presentation/widgets/seller_status_badge.dart';
import '../../application/controllers/seller_product_details_controller.dart';
import '../../domain/entities/seller_product.dart';
import '../widgets/seller_product_status_badge.dart';

class SellerProductDetailsPage extends StatelessWidget {
  const SellerProductDetailsPage({
    required this.controller,
    required this.onBack,
    required this.onEdit,
    required this.onDeleted,
    super.key,
  });

  final SellerProductDetailsController controller;
  final VoidCallback onBack;
  final ValueChanged<SellerProduct> onEdit;
  final VoidCallback onDeleted;

  @override
  Widget build(BuildContext context) {
    return SellerRecordPage<SellerProduct>(
      controller: controller,
      title: 'Product Details',
      onBack: onBack,
      notFoundMessage: 'This product is no longer available.',
      contentBuilder: _buildContent,
    );
  }

  List<Widget> _buildContent(BuildContext context, SellerProduct product) {
    const SizedBox gap = SizedBox(height: 14);
    final bool isBusy = controller.isSubmitting;
    return <Widget>[
      SellerSectionCard(
        title: product.name,
        action: SellerProductStatusBadge(status: product.status),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Text(
            product.description,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12.5,
              height: 1.4,
            ),
          ),
        ),
      ),
      gap,
      SellerSectionCard(
        title: 'Policy Terms',
        child: Column(
          children: <Widget>[
            SellerInfoRow(label: 'Category', value: product.category.label),
            SellerInfoRow(
              label: 'Yearly premium',
              value: SellerFormatters.currency(product.annualPremium),
            ),
            SellerInfoRow(
              label: 'Coverage amount',
              value: SellerFormatters.currency(product.coverageAmount),
            ),
            SellerInfoRow(
              label: 'Duration',
              value: SellerFormatters.duration(product.durationMonths),
            ),
            SellerInfoRow(
              label: 'Active policies',
              value: SellerFormatters.number(product.activePolicyCount),
            ),
            SellerInfoRow(
              label: 'Last updated',
              value: SellerFormatters.date(product.updatedAt),
            ),
          ],
        ),
      ),
      gap,
      SellerSectionCard(
        title: 'Covered Events',
        child: SellerBulletList(items: product.coveredEvents),
      ),
      if (product.exclusions.isNotEmpty) ...<Widget>[
        gap,
        SellerSectionCard(
          title: 'Exclusions',
          child: SellerBulletList(
            items: product.exclusions,
            icon: Icons.block_rounded,
            color: AppColors.danger,
          ),
        ),
      ],
      gap,
      SellerSectionCard(
        title: 'Terms & Conditions',
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Text(
            product.terms,
            style: const TextStyle(
              color: Colors.black87,
              fontSize: 12.5,
              height: 1.45,
            ),
          ),
        ),
      ),
      const SizedBox(height: 20),
      GlassActionButton(
        key: const Key('seller_product_edit'),
        label: 'Edit Product',
        onPressed: isBusy ? null : () => onEdit(product),
      ),
      const SizedBox(height: 12),
      SellerActionButton(
        key: const Key('seller_product_toggle_status'),
        label: product.isActive ? 'Deactivate Product' : 'Activate Product',
        icon: product.isActive
            ? Icons.pause_circle_outline_rounded
            : Icons.play_circle_outline_rounded,
        tone: product.isActive
            ? SellerStatusTone.warning
            : SellerStatusTone.success,
        onPressed: isBusy ? null : () => _toggleStatus(context, product),
      ),
      const SizedBox(height: 12),
      SellerActionButton(
        key: const Key('seller_product_delete'),
        label: 'Delete Product',
        icon: Icons.delete_outline_rounded,
        tone: SellerStatusTone.danger,
        onPressed: isBusy || !product.canBeDeleted
            ? null
            : () => _delete(context, product),
      ),
      if (!product.canBeDeleted)
        const Padding(
          padding: EdgeInsets.only(top: 8),
          child: Text(
            'Products with active policies cannot be deleted. Deactivate it to stop new applications.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.textSecondary, fontSize: 11),
          ),
        ),
    ];
  }

  Future<void> _toggleStatus(
    BuildContext context,
    SellerProduct product,
  ) async {
    if (product.isActive) {
      final bool confirmed = await showSellerConfirmation(
        context,
        title: 'Deactivate product?',
        message:
            'Customers will no longer be able to apply for ${product.name}. Existing policies stay valid.',
        confirmLabel: 'Deactivate',
        tone: SellerStatusTone.warning,
      );
      if (!confirmed) {
        return;
      }
    }
    await controller.toggleStatus();
  }

  Future<void> _delete(BuildContext context, SellerProduct product) async {
    final bool confirmed = await showSellerConfirmation(
      context,
      title: 'Delete product?',
      message: '${product.name} will be permanently removed.',
      confirmLabel: 'Delete',
      tone: SellerStatusTone.danger,
    );
    if (confirmed && await controller.delete() && context.mounted) {
      onDeleted();
    }
  }
}
