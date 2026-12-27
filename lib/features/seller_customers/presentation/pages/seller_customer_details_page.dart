import 'package:flutter/material.dart';

import '../../../seller_shared/presentation/formatters/seller_formatters.dart';
import '../../../seller_shared/presentation/widgets/seller_record_page.dart';
import '../../../seller_shared/presentation/widgets/seller_section_card.dart';
import '../../../seller_shared/presentation/widgets/seller_status_badge.dart';
import '../../application/controllers/seller_customer_details_controller.dart';
import '../../domain/entities/seller_customer.dart';

class SellerCustomerDetailsPage extends StatelessWidget {
  const SellerCustomerDetailsPage({
    required this.controller,
    required this.onBack,
    super.key,
  });

  final SellerCustomerDetailsController controller;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return SellerRecordPage<SellerCustomer>(
      controller: controller,
      title: 'Customer Details',
      onBack: onBack,
      notFoundMessage: 'This customer is no longer available.',
      contentBuilder: (BuildContext context, SellerCustomer customer) {
        return <Widget>[
          SellerSectionCard(
            title: customer.fullName,
            action: customer.isIdentityVerified
                ? const SellerStatusBadge(
                    label: 'Identity Verified',
                    tone: SellerStatusTone.success,
                  )
                : const SellerStatusBadge(
                    label: 'Not Verified',
                    tone: SellerStatusTone.warning,
                  ),
            child: Column(
              children: <Widget>[
                SellerInfoRow(label: 'Email', value: customer.email),
                SellerInfoRow(label: 'Phone', value: customer.phone),
                SellerInfoRow(label: 'City', value: customer.city),
                SellerInfoRow(
                  label: 'CNIC',
                  value: customer.maskedIdentityNumber,
                ),
              ],
            ),
          ),
          for (final SellerCustomerPolicy policy
              in customer.policies) ...<Widget>[
            const SizedBox(height: 14),
            _PolicyCard(policy: policy),
          ],
        ];
      },
    );
  }
}

class _PolicyCard extends StatelessWidget {
  const _PolicyCard({required this.policy});

  final SellerCustomerPolicy policy;

  @override
  Widget build(BuildContext context) {
    return SellerSectionCard(
      title: policy.productName,
      action: policy.isActive
          ? const SellerStatusBadge(
              label: 'Active',
              tone: SellerStatusTone.success,
            )
          : const SellerStatusBadge(
              label: 'Expired',
              tone: SellerStatusTone.neutral,
            ),
      child: Column(
        children: <Widget>[
          SellerInfoRow(label: 'Policy number', value: policy.policyNumber),
          SellerInfoRow(
            label: 'Yearly premium',
            value: SellerFormatters.currency(policy.annualPremium),
          ),
          SellerInfoRow(
            label: 'Coverage',
            value: SellerFormatters.currency(policy.coverageAmount),
          ),
          SellerInfoRow(
            label: 'Valid',
            value:
                '${SellerFormatters.date(policy.startDate)} to ${SellerFormatters.date(policy.expiryDate)}',
          ),
        ],
      ),
    );
  }
}
