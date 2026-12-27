import '../../../seller_shared/application/controllers/seller_list_controller.dart';
import '../../domain/entities/seller_notification.dart';
import '../../domain/repositories/seller_notifications_repository.dart';

enum SellerNotificationFilter { all, unread }

class SellerNotificationsController
    extends SellerListController<SellerNotification, SellerNotificationFilter> {
  SellerNotificationsController({
    required SellerNotificationsRepository repository,
  }) : _repository = repository,
       super(initialFilter: SellerNotificationFilter.all);

  final SellerNotificationsRepository _repository;
  bool _isMarkingAll = false;

  int get unreadCount => countFor(SellerNotificationFilter.unread);
  bool get canMarkAllAsRead => unreadCount > 0 && !_isMarkingAll;

  @override
  String get failureMessage =>
      'Unable to load notifications. Please try again.';

  @override
  Future<List<SellerNotification>> fetchItems() =>
      _repository.getNotifications();

  @override
  bool matchesFilter(SellerNotification item, SellerNotificationFilter filter) {
    return switch (filter) {
      SellerNotificationFilter.all => true,
      SellerNotificationFilter.unread => !item.isRead,
    };
  }

  @override
  String searchableText(SellerNotification item) =>
      '${item.title} ${item.message}';

  @override
  int compareItems(SellerNotification first, SellerNotification second) =>
      second.createdAt.compareTo(first.createdAt);

  /// Returns false when the notification could not be marked as read.
  Future<bool> markAsRead(SellerNotification notification) async {
    if (notification.isRead) {
      return true;
    }
    return _change(() => _repository.markAsRead(notification.id));
  }

  Future<bool> markAllAsRead() async {
    if (!canMarkAllAsRead) {
      return false;
    }
    _isMarkingAll = true;
    notifyListenersSafely();
    final bool succeeded = await _change(_repository.markAllAsRead);
    _isMarkingAll = false;
    notifyListenersSafely();
    return succeeded;
  }

  Future<bool> _change(Future<void> Function() action) async {
    try {
      await action();
    } catch (_) {
      return false;
    }
    await load();
    return true;
  }
}
