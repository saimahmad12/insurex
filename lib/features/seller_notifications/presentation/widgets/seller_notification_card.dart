import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/glass_container.dart';
import '../../../seller_shared/presentation/formatters/seller_formatters.dart';
import '../../domain/entities/seller_notification.dart';

class SellerNotificationCard extends StatelessWidget {
  const SellerNotificationCard({
    required this.notification,
    required this.onPressed,
    super.key,
  });

  final SellerNotification notification;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final bool isUnread = !notification.isRead;
    return Semantics(
      button: true,
      label: isUnread ? 'Unread' : null,
      child: GlassContainer(
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onPressed,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Icon(
                    switch (notification.type) {
                      SellerNotificationType.application =>
                        Icons.assignment_outlined,
                      SellerNotificationType.claim => Icons.fact_check_outlined,
                      SellerNotificationType.account => Icons.verified_outlined,
                    },
                    color: AppColors.blue,
                    size: 22,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          notification.title,
                          style: TextStyle(
                            color: Colors.black87,
                            fontSize: 14,
                            fontWeight: isUnread
                                ? FontWeight.w800
                                : FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          notification.message,
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                            height: 1.35,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          SellerFormatters.date(notification.createdAt),
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 10.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (isUnread)
                    Container(
                      key: Key('seller_unread_${notification.id}'),
                      width: 9,
                      height: 9,
                      margin: const EdgeInsets.only(left: 8, top: 5),
                      decoration: const BoxDecoration(
                        color: AppColors.blue,
                        shape: BoxShape.circle,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
