import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'seller_portal_harness.dart';

void main() {
  testWidgets('edits contact details on a narrow screen', (
    WidgetTester tester,
  ) async {
    await openSellerPortal(tester, size: const Size(320, 640));
    await openSellerTab(tester, 'profile');
    expect(find.text('LIC-SYN-4471'), findsOneWidget);
    await tapSellerKey(tester, 'seller_profile_edit');
    await tester.enterText(
      find.byKey(const Key('seller_profile_field_officeAddress')),
      '5 Example Road, Karachi',
    );
    await tapSellerKey(tester, 'seller_profile_save');
    expect(find.text('5 Example Road, Karachi'), findsOneWidget);
    expect(find.text('Company Profile'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('every menu entry opens a page', (WidgetTester tester) async {
    await openSellerPortal(tester);
    await openSellerTab(tester, 'profile');
    for (final (String name, String title) in <(String, String)>[
      ('customers', 'Customers'),
      ('reports', 'Reports & Analytics'),
      ('password', 'Change Password'),
      ('help', 'Help and Support'),
      ('privacy', 'Privacy Policy'),
      ('terms', 'Terms and Conditions'),
    ]) {
      await tapSellerKey(tester, 'seller_menu_$name');
      expect(find.text(title), findsWidgets, reason: name);
      expect(find.text('Company Profile'), findsNothing, reason: name);
      tester.state<NavigatorState>(find.byType(Navigator).first).pop();
      await tester.pumpAndSettle();
      expect(find.text('Company Profile'), findsOneWidget, reason: name);
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('logging out returns to the login page', (
    WidgetTester tester,
  ) async {
    await openSellerPortal(tester);
    await openSellerTab(tester, 'profile');
    await tapSellerKey(tester, 'seller_profile_logout');
    await tapSellerKey(tester, 'seller_confirm_button');
    expect(find.text('Company Profile'), findsNothing);
    final NavigatorState navigator = tester.state<NavigatorState>(
      find.byType(Navigator).first,
    );
    expect(navigator.canPop(), isFalse);
  });
}
