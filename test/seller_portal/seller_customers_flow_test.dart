import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'seller_portal_harness.dart';

void main() {
  testWidgets('an approved applicant becomes a customer', (
    WidgetTester tester,
  ) async {
    await openSellerPortal(tester);
    await openSellerTab(tester, 'applications');
    await tapSellerKey(tester, 'seller_application_APP-SYN-1048');
    await tapSellerKey(tester, 'seller_application_approve');
    await tapSellerKey(tester, 'seller_confirm_button');
    await tapSellerKey(tester, 'seller_page_back');

    await openSellerTab(tester, 'home');
    await tapSellerKey(tester, 'seller_summary_active_policies');
    expect(find.text('Active (7)'), findsOneWidget);
    await tester.enterText(
      find.byKey(const Key('seller_search_field')),
      'Ayesha',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ayesha Rahman').last);
    await tester.pumpAndSettle();
    expect(find.text('Customer Details'), findsOneWidget);
    expect(find.text('POL-SYN-2301'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('summary cards open the matching tab and filter', (
    WidgetTester tester,
  ) async {
    await openSellerPortal(tester);
    await tapSellerKey(tester, 'seller_summary_pending_settlements');
    expect(
      find.byKey(const Key('seller_navigation_claims_selected')),
      findsOneWidget,
    );
    expect(find.byKey(const Key('seller_claim_CLM-SYN-7815')), findsOneWidget);
    expect(find.byKey(const Key('seller_claim_CLM-SYN-7824')), findsNothing);
  });
}
