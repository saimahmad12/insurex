import 'package:flutter/material.dart';

import '../../../seller_shared/presentation/widgets/seller_status_badge.dart';
import '../../domain/entities/seller_product.dart';

class SellerProductStatusBadge extends StatelessWidget {
  const SellerProductStatusBadge({required this.status, super.key});

  final SellerProductStatus status;

  @override
  Widget build(BuildContext context) {
    return switch (status) {
      SellerProductStatus.active => const SellerStatusBadge(
        label: 'Active',
        tone: SellerStatusTone.success,
      ),
      SellerProductStatus.inactive => const SellerStatusBadge(
        label: 'Inactive',
        tone: SellerStatusTone.neutral,
      ),
    };
  }
}
