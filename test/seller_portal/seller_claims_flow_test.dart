import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'seller_portal_harness.dart';

void main() {
  void expectNoManualDecision() {
    for (final String action in <String>[
      'approve',
      'reject',
      'request_evidence',
    ]) {
      expect(find.byKey(Key('seller_claim_$action')), findsNothing);
    }
  }

  testWidgets('a low risk claim is already approved and can be settled', (
    WidgetTester tester,
  ) async {
    await openSellerPortal(tester);
    await openSellerTab(tester, 'claims');
    await tapSellerKey(tester, 'seller_claim_CLM-SYN-7821');
    expect(find.text('18%'), findsOneWidget);
    expect(find.text('Automatic Decision'), findsOneWidget);
    expect(find.textContaining('Approved automatically'), findsOneWidget);
    expectNoManualDecision();

    await tapSellerKey(tester, 'seller_claim_settle');
    await tapSellerKey(tester, 'seller_confirm_button');
    expect(find.byKey(const Key('seller_claim_settle')), findsNothing);
    await tapSellerKey(tester, 'seller_page_back');
    expect(find.text('To Settle (1)'), findsOneWidget);
    expect(find.text('Settled (2)'), findsOneWidget);
  });

  for (final (String id, String text) in <(String, String)>[
    ('CLM-SYN-7824', 'Rejected automatically'),
    ('CLM-SYN-7819', 'More evidence requested automatically'),
    ('CLM-SYN-7826', 'decided automatically as soon as'),
  ]) {
    testWidgets('$id offers no action on a narrow screen', (
      WidgetTester tester,
    ) async {
      await openSellerPortal(tester, size: const Size(320, 640));
      await openSellerTab(tester, 'claims');
      await tapSellerKey(tester, 'seller_claim_$id');
      expect(find.textContaining(text), findsOneWidget);
      expectNoManualDecision();
      expect(find.byKey(const Key('seller_claim_settle')), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }
}
