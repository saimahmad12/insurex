import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'seller_portal_harness.dart';

void main() {
  testWidgets('approves an application and moves it out of the queue', (
    WidgetTester tester,
  ) async {
    await openSellerPortal(tester);
    await openSellerTab(tester, 'applications');
    expect(find.text('Awaiting (2)'), findsOneWidget);

    await tapSellerKey(tester, 'seller_application_APP-SYN-1048');
    await tapSellerKey(tester, 'seller_application_approve');
    await tapSellerKey(tester, 'seller_confirm_button');
    expect(find.text('Application approved.'), findsOneWidget);
    expect(find.byKey(const Key('seller_application_approve')), findsNothing);

    await tapSellerKey(tester, 'seller_page_back');
    expect(find.text('Awaiting (1)'), findsOneWidget);
    expect(find.text('Approved (2)'), findsOneWidget);
  });

  testWidgets('rejecting requires a meaningful reason', (
    WidgetTester tester,
  ) async {
    await openSellerPortal(tester, size: const Size(320, 640));
    await openSellerTab(tester, 'applications');
    await tapSellerKey(tester, 'seller_application_APP-SYN-1045');
    expect(
      find.byKey(const Key('seller_application_blockers')),
      findsOneWidget,
    );

    await tapSellerKey(tester, 'seller_application_reject');
    await tapSellerKey(tester, 'seller_reason_submit');
    expect(find.text('Enter a reason.'), findsOneWidget);
    await tester.enterText(
      find.byKey(const Key('seller_reason_field')),
      'The property is vacant.',
    );
    await tapSellerKey(tester, 'seller_reason_submit');
    expect(find.text('The property is vacant.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
