import '../entities/seller_notification.dart';

abstract interface class SellerNotificationsRepository {
  Future<List<SellerNotification>> getNotifications();

  Future<void> markAsRead(String notificationId);

  Future<void> markAllAsRead();
}
