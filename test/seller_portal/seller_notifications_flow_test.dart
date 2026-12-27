import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'seller_portal_harness.dart';

void main() {
  Finder badge(String count) => find.descendant(
    of: find.byKey(const Key('seller_dashboard_unread_badge')),
    matching: find.text(count),
  );

  testWidgets('opens the related claim and updates the bell badge', (
    WidgetTester tester,
  ) async {
    await openSellerPortal(tester);
    expect(badge('3'), findsOneWidget);

    await tapSellerKey(tester, 'seller_dashboard_notifications');
    await tapSellerKey(tester, 'seller_notification_NTF-SYN-4');
    expect(find.text('Claim Details'), findsOneWidget);
    await tapSellerKey(tester, 'seller_page_back');
    expect(find.byKey(const Key('seller_unread_NTF-SYN-4')), findsNothing);
    await tapSellerKey(tester, 'seller_page_back');
    expect(badge('2'), findsOneWidget);
  });

  testWidgets('marks everything as read on a narrow screen', (
    WidgetTester tester,
  ) async {
    await openSellerPortal(tester, size: const Size(320, 640));
    await tapSellerKey(tester, 'seller_dashboard_notifications');
    await tapSellerKey(tester, 'seller_notifications_mark_all');
    expect(find.text('Unread (0)'), findsOneWidget);
    await tapSellerKey(tester, 'seller_page_back');
    expect(
      find.byKey(const Key('seller_dashboard_unread_badge')),
      findsNothing,
    );
    expect(tester.takeException(), isNull);
  });
}
