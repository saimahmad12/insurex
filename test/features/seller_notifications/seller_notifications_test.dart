import 'package:flutter_test/flutter_test.dart';
import 'package:insurancex/features/seller_notifications/application/controllers/seller_notifications_controller.dart';
import 'package:insurancex/features/seller_notifications/data/repositories/mock_seller_notifications_repository.dart';
import 'package:insurancex/features/seller_notifications/domain/entities/seller_notification.dart';

void main() {
  late MockSellerNotificationsRepository repository;
  late SellerNotificationsController controller;

  setUp(() async {
    repository = MockSellerNotificationsRepository(delay: Duration.zero);
    controller = SellerNotificationsController(repository: repository);
    await controller.load();
  });

  test('shows the newest first and filters unread', () {
    expect(controller.visibleItems.first.id, 'NTF-SYN-6');
    expect(controller.unreadCount, 3);
    controller.changeFilter(SellerNotificationFilter.unread);
    expect(
      controller.visibleItems.every((SellerNotification item) => !item.isRead),
      isTrue,
    );
  });

  test('marks one and then all as read', () async {
    expect(await controller.markAsRead(controller.items.first), isTrue);
    expect(controller.unreadCount, 2);
    expect(await controller.markAllAsRead(), isTrue);
    expect(controller.unreadCount, 0);
    expect(controller.canMarkAllAsRead, isFalse);
  });

  test('keeps notifications unread when the request fails', () async {
    repository.shouldFail = true;
    expect(await controller.markAsRead(controller.items.first), isFalse);
    expect(await controller.markAllAsRead(), isFalse);
    expect(controller.unreadCount, 3);
    expect(controller.canMarkAllAsRead, isTrue);
  });
}
