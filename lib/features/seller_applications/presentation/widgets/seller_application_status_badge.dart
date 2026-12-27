import 'package:flutter/material.dart';

import '../../../seller_shared/presentation/widgets/seller_status_badge.dart';
import '../../domain/entities/seller_application.dart';

class SellerApplicationStatusBadge extends StatelessWidget {
  const SellerApplicationStatusBadge({required this.status, super.key});

  final SellerApplicationReviewStatus status;

  @override
  Widget build(BuildContext context) {
    return switch (status) {
      SellerApplicationReviewStatus.awaitingReview => const SellerStatusBadge(
        label: 'Awaiting Review',
        tone: SellerStatusTone.info,
      ),
      SellerApplicationReviewStatus.documentsRequired =>
        const SellerStatusBadge(
          label: 'Documents Required',
          tone: SellerStatusTone.warning,
        ),
      SellerApplicationReviewStatus.approved => const SellerStatusBadge(
        label: 'Approved',
        tone: SellerStatusTone.success,
      ),
      SellerApplicationReviewStatus.rejected => const SellerStatusBadge(
        label: 'Rejected',
        tone: SellerStatusTone.danger,
      ),
    };
  }
}
