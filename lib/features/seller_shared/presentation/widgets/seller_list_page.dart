import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../application/controllers/seller_list_controller.dart';
import 'seller_filter_tabs.dart';
import 'seller_page.dart';
import 'seller_page_header.dart';
import 'seller_search_field.dart';
import 'seller_state_view.dart';

/// Shared layout for searchable and filterable seller lists.
class SellerListPage<T, F extends Enum> extends StatelessWidget {
  const SellerListPage({
    required this.controller,
    required this.title,
    required this.subtitle,
    required this.searchHint,
    required this.filters,
    required this.filterLabelOf,
    required this.emptyIcon,
    required this.emptyTitle,
    required this.emptyMessage,
    required this.itemBuilder,
    this.onBack,
    this.headerAction,
    super.key,
  });

  final SellerListController<T, F> controller;
  final String title;
  final String subtitle;
  final String searchHint;
  final List<F> filters;
  final String Function(F filter) filterLabelOf;
  final IconData emptyIcon;
  final String emptyTitle;
  final String emptyMessage;
  final Widget Function(BuildContext context, T item) itemBuilder;
  final VoidCallback? onBack;
  final Widget? headerAction;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (BuildContext context, Widget? child) {
        return SellerPage(
          onRefresh: controller.load,
          children: <Widget>[
            SellerPageHeader(
              title: title,
              subtitle: subtitle,
              onBack: onBack,
              action: headerAction,
            ),
            const SizedBox(height: 18),
            ...switch (controller.status) {
              SellerListStatus.initial ||
              SellerListStatus.loading => const <Widget>[SellerLoadingView()],
              SellerListStatus.failure => <Widget>[
                SellerMessageView(
                  key: const Key('seller_list_error'),
                  icon: Icons.cloud_off_outlined,
                  title: 'Something went wrong',
                  message: controller.errorMessage ?? 'Please try again.',
                  actionLabel: 'Try Again',
                  onAction: controller.load,
                ),
              ],
              SellerListStatus.loaded => _buildLoaded(context),
            },
          ],
        );
      },
    );
  }

  List<Widget> _buildLoaded(BuildContext context) {
    final List<T> visibleItems = controller.visibleItems;
    return <Widget>[
      SellerSearchField(
        hintText: searchHint,
        initialValue: controller.query,
        onChanged: controller.updateQuery,
      ),
      const SizedBox(height: 12),
      SellerFilterTabs<F>(
        filters: filters,
        selectedFilter: controller.selectedFilter,
        labelOf: filterLabelOf,
        countOf: controller.countFor,
        onSelected: controller.changeFilter,
      ),
      const SizedBox(height: 14),
      if (controller.isRefreshing) ...<Widget>[
        LinearProgressIndicator(
          key: const Key('seller_list_refreshing'),
          minHeight: 3,
          color: AppColors.blue,
          backgroundColor: AppColors.blue.withValues(alpha: 0.12),
        ),
        const SizedBox(height: 12),
      ],
      if (controller.errorMessage != null) ...<Widget>[
        SellerInlineError(
          message: controller.errorMessage!,
          onRetry: controller.load,
        ),
        const SizedBox(height: 12),
      ],
      if (visibleItems.isEmpty)
        SellerMessageView(
          key: const Key('seller_list_empty'),
          icon: emptyIcon,
          title: emptyTitle,
          message: controller.query.trim().isEmpty
              ? emptyMessage
              : 'No results match your search. Try another search or filter.',
        )
      else
        for (final T item in visibleItems)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: itemBuilder(context, item),
          ),
    ];
  }
}
