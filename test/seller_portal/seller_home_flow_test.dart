import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'seller_portal_harness.dart';

void main() {
  Finder metric(String name, String value) => find.descendant(
    of: find.byKey(Key('seller_summary_$name')),
    matching: find.text(value),
    matchRoot: true,
  );

  testWidgets('a settled claim updates the Home figures', (
    WidgetTester tester,
  ) async {
    await openSellerPortal(tester);
    expect(metric('pending_settlements', 'PKR 1,295,000'), findsOneWidget);
    await tapSellerKey(tester, 'seller_summary_pending_settlements');
    await tapSellerKey(tester, 'seller_claim_CLM-SYN-7815');
    await tapSellerKey(tester, 'seller_claim_settle');
    await tapSellerKey(tester, 'seller_confirm_button');
    await tapSellerKey(tester, 'seller_page_back');
    await openSellerTab(tester, 'home');
    expect(metric('pending_settlements', 'PKR 385,000'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
