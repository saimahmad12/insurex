import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../application/controllers/seller_record_controller.dart';
import 'seller_page.dart';
import 'seller_page_header.dart';
import 'seller_state_view.dart';

/// Shared layout for the details of one seller record.
class SellerRecordPage<T extends Object> extends StatelessWidget {
  const SellerRecordPage({
    required this.controller,
    required this.title,
    required this.onBack,
    required this.notFoundMessage,
    required this.contentBuilder,
    super.key,
  });

  final SellerRecordController<T> controller;
  final String title;
  final VoidCallback onBack;
  final String notFoundMessage;
  final List<Widget> Function(BuildContext context, T record) contentBuilder;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: AnimatedBuilder(
        animation: controller,
        builder: (BuildContext context, Widget? child) {
          final T? record = controller.record;
          final bool isLoaded =
              controller.status == SellerRecordStatus.loaded && record != null;
          return SellerPage(
            children: <Widget>[
              SellerPageHeader(title: title, onBack: onBack),
              const SizedBox(height: 18),
              if (controller.isSubmitting) ...<Widget>[
                LinearProgressIndicator(
                  key: const Key('seller_record_submitting'),
                  minHeight: 3,
                  color: AppColors.blue,
                  backgroundColor: AppColors.blue.withValues(alpha: 0.12),
                ),
                const SizedBox(height: 12),
              ],
              if (isLoaded)
                ...contentBuilder(context, record)
              else
                _buildState(),
              if (isLoaded &&
                  controller.actionErrorMessage != null) ...<Widget>[
                const SizedBox(height: 14),
                SellerInlineError(message: controller.actionErrorMessage!),
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _buildState() {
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
