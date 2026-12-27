import '../../domain/entities/seller_notification.dart';
import '../../domain/repositories/seller_notifications_repository.dart';

class MockSellerNotificationsRepository
    implements SellerNotificationsRepository {
  MockSellerNotificationsRepository({
    this.delay = const Duration(milliseconds: 400),
    this.shouldFail = false,
    List<SellerNotification>? initialNotifications,
    DateTime Function()? clock,
  }) : _notifications = <SellerNotification>[
         ...initialNotifications ??
             _defaultNotifications((clock ?? DateTime.now)()),
       ];

  final Duration delay;
  final List<SellerNotification> _notifications;
  bool shouldFail;

  @override
  Future<List<SellerNotification>> getNotifications() async {
    await _respond();
    return List<SellerNotification>.unmodifiable(_notifications);
  }

  @override
  Future<void> markAsRead(String notificationId) async {
    await _respond();
    final int index = _notifications.indexWhere(
      (SellerNotification item) => item.id == notificationId,
    );
    if (index < 0) {
      throw StateError('Unknown notification.');
    }
    _notifications[index] = _notifications[index].markedAsRead();
  }

  @override
  Future<void> markAllAsRead() async {
    await _respond();
    for (int index = 0; index < _notifications.length; index++) {
      _notifications[index] = _notifications[index].markedAsRead();
    }
  }

  Future<void> _respond() async {
    if (delay > Duration.zero) {
      await Future<void>.delayed(delay);
    }
    if (shouldFail) {
      throw StateError('Synthetic seller notifications failure.');
    }
  }

  static List<SellerNotification> _defaultNotifications(DateTime now) {
    return <SellerNotification>[
      SellerNotification(
        id: 'NTF-SYN-6',
        type: SellerNotificationType.claim,
        title: 'New claim submitted',
        message: 'Hina Malik submitted claim CLM-SYN-7826.',
        createdAt: now.subtract(const Duration(hours: 2)),
        isRead: false,
        recordId: 'CLM-SYN-7826',
      ),
      SellerNotification(
        id: 'NTF-SYN-5',
        type: SellerNotificationType.application,
        title: 'New policy application',
        message: 'Ayesha Rahman applied for Secure Health Plus.',
        createdAt: now.subtract(const Duration(hours: 5)),
        isRead: false,
        recordId: 'APP-SYN-1048',
      ),
      SellerNotification(
        id: 'NTF-SYN-4',
        type: SellerNotificationType.claim,
        title: 'Claim rejected automatically',
        message: 'Claim CLM-SYN-7824 has a high AI risk score.',
        createdAt: now.subtract(const Duration(days: 2)),
        isRead: false,
        recordId: 'CLM-SYN-7824',
      ),
      SellerNotification(
        id: 'NTF-SYN-3',
        type: SellerNotificationType.claim,
        title: 'Claim waiting for settlement',
        message:
            'Claim CLM-SYN-7815 was approved automatically and can be settled.',
        createdAt: now.subtract(const Duration(days: 4)),
        isRead: true,
        recordId: 'CLM-SYN-7815',
      ),
      SellerNotification(
        id: 'NTF-SYN-1',
        type: SellerNotificationType.account,
        title: 'Company account approved',
        message: 'Your company can now sell insurance on InsureX.',
        createdAt: now.subtract(const Duration(days: 210)),
        isRead: true,
      ),
    ];
  }
}
