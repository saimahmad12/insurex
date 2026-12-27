import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'seller_portal_harness.dart';

void main() {
  testWidgets('approves a claim and then settles it', (
    WidgetTester tester,
  ) async {
    await openSellerPortal(tester);
    await openSellerTab(tester, 'claims');
    await tapSellerKey(tester, 'seller_claim_CLM-SYN-7821');
    expect(find.text('18%'), findsOneWidget);
    expect(find.text('Original'), findsNWidgets(2));

    await tapSellerKey(tester, 'seller_claim_approve');
    await tester.enterText(
      find.byKey(const Key('seller_claim_amount_field')),
      '999999999',
    );
    await tapSellerKey(tester, 'seller_claim_approval_submit');
    expect(find.text('Enter an amount up to PKR 385,000.'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('seller_claim_amount_field')),
      '350000',
    );
    await tester.enterText(
      find.byKey(const Key('seller_claim_reason_field')),
      'Repair estimate is reasonable.',
    );
    await tapSellerKey(tester, 'seller_claim_approval_submit');
    expect(find.text('PKR 350,000'), findsOneWidget);

    // Wait for the confirmation message to leave the button area.
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await tapSellerKey(tester, 'seller_claim_settle');
    await tapSellerKey(tester, 'seller_confirm_button');
    expect(find.byKey(const Key('seller_claim_settle')), findsNothing);
    await tapSellerKey(tester, 'seller_page_back');
    expect(find.text('Open (3)'), findsOneWidget);
    expect(find.text('Settled (2)'), findsOneWidget);
  });

  testWidgets('pending analysis is explained on a narrow screen', (
    WidgetTester tester,
  ) async {
    await openSellerPortal(tester, size: const Size(320, 640));
    await openSellerTab(tester, 'claims');
    await tapSellerKey(tester, 'seller_claim_CLM-SYN-7826');
    expect(
      find.byKey(const Key('seller_claim_analysis_pending')),
      findsOneWidget,
    );
    expect(find.text('Not Analysed'), findsOneWidget);
    await tapSellerKey(tester, 'seller_claim_approve');
    expect(find.textContaining('analysis is not available'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
