import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../seller_shared/presentation/widgets/seller_list_page.dart';
import '../../../seller_shared/presentation/widgets/seller_page_header.dart';
import '../../application/controllers/seller_notifications_controller.dart';
import '../../domain/entities/seller_notification.dart';
import '../widgets/seller_notification_card.dart';

class SellerNotificationsPage extends StatelessWidget {
  const SellerNotificationsPage({
    required this.controller,
    required this.onBack,
    required this.onNotificationPressed,
    required this.onMarkAllAsRead,
    super.key,
  });

  final SellerNotificationsController controller;
  final VoidCallback onBack;
  final ValueChanged<SellerNotification> onNotificationPressed;
  final VoidCallback onMarkAllAsRead;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: SellerListPage<SellerNotification, SellerNotificationFilter>(
        controller: controller,
        title: 'Notifications',
        subtitle: 'Updates about applications and claims',
        searchHint: 'Search notifications',
        onBack: onBack,
        headerAction: AnimatedBuilder(
          animation: controller,
          builder: (BuildContext context, Widget? child) => SellerHeaderButton(
            key: const Key('seller_notifications_mark_all'),
            tooltip: 'Mark all as read',
            icon: Icons.done_all_rounded,
            onPressed: controller.canMarkAllAsRead ? onMarkAllAsRead : null,
          ),
        ),
        filters: SellerNotificationFilter.values,
        filterLabelOf: (SellerNotificationFilter filter) => switch (filter) {
          SellerNotificationFilter.all => 'All',
          SellerNotificationFilter.unread => 'Unread',
        },
        emptyIcon: Icons.notifications_none_rounded,
        emptyTitle: 'No notifications',
        emptyMessage: 'You are up to date.',
        itemBuilder: (BuildContext context, SellerNotification notification) {
          return SellerNotificationCard(
            key: Key('seller_notification_${notification.id}'),
            notification: notification,
            onPressed: () => onNotificationPressed(notification),
          );
        },
      ),
    );
  }
}
