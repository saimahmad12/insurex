import 'package:flutter/material.dart';

import '../../application/controllers/seller_record_controller.dart';
import 'seller_state_view.dart';

/// Shows the loading, missing and failed states of a seller record.
class SellerRecordStateView extends StatelessWidget {
  const SellerRecordStateView({
    required this.controller,
    required this.notFoundMessage,
    required this.onBack,
    super.key,
  });

  final SellerRecordController<Object> controller;
  final String notFoundMessage;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return switch (controller.status) {
      SellerRecordStatus.notFound => SellerMessageView(
        key: const Key('seller_record_not_found'),
        icon: Icons.search_off_rounded,
        title: 'Not found',
        message: notFoundMessage,
        actionLabel: 'Go Back',
        onAction: onBack,
      ),
      SellerRecordStatus.failure => SellerMessageView(
        key: const Key('seller_record_error'),
        icon: Icons.cloud_off_outlined,
        title: 'Something went wrong',
        message: controller.errorMessage ?? 'Please try again.',
        actionLabel: 'Try Again',
        onAction: controller.load,
      ),
      _ => const SellerLoadingView(),
    };
  }
}
