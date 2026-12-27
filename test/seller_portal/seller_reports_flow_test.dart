import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'seller_portal_harness.dart';

void main() {
  for (final Size size in const <Size>[Size(320, 640), Size(390, 844)]) {
    testWidgets('premium card opens reports at width ${size.width}', (
      WidgetTester tester,
    ) async {
      await openSellerPortal(tester, size: size);
      await tapSellerKey(tester, 'seller_summary_premium_collected');
      expect(find.text('Reports & Analytics'), findsOneWidget);
      expect(find.text('PKR 359,000'), findsOneWidget);

      await tapSellerKey(tester, 'seller_filter_threeMonths');
      expect(find.text('PKR 359,000'), findsNothing);
      expect(find.text('Claims by Status'), findsOneWidget);
      expect(find.text('AI Fraud Risk'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
