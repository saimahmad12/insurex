enum SellerNotificationType { application, claim, account }

class SellerNotification {
  const SellerNotification({
    required this.id,
    required this.type,
    required this.title,
    required this.message,
    required this.createdAt,
    required this.isRead,
    this.recordId,
  });

  final String id;
  final SellerNotificationType type;
  final String title;
  final String message;
  final DateTime createdAt;
  final bool isRead;

  /// The application or claim this notification is about, if any.
  final String? recordId;

  SellerNotification markedAsRead() => SellerNotification(
    id: id,
    type: type,
    title: title,
    message: message,
    createdAt: createdAt,
    isRead: true,
    recordId: recordId,
  );
}
