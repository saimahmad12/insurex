import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'seller_portal_harness.dart';

void main() {
  testWidgets('creates a product and shows it in the list', (
    WidgetTester tester,
  ) async {
    await openSellerPortal(tester);
    await openSellerTab(tester, 'products');
    await tapSellerKey(tester, 'seller_add_product');

    await tapSellerKey(tester, 'seller_product_save');
    expect(find.text('Select an insurance category.'), findsOneWidget);

    Future<void> enter(String field, String value) async {
      final Finder finder = find.byKey(Key('seller_product_field_$field'));
      await tester.ensureVisible(finder);
      await tester.enterText(finder, value);
    }

    await enter('name', 'Crop Protect');
    await tapSellerKey(tester, 'seller_product_field_category');
    await tester.tap(find.text('Agriculture').last);
    await tester.pumpAndSettle();
    await enter('description', 'Protection for seasonal crops.');
    await enter('annualPremium', '20000');
    await enter('coverageAmount', '500000');
    await enter('coveredEvents', 'Drought');
    await enter('terms', 'Report crop damage within seven days.');
    await tapSellerKey(tester, 'seller_product_save');

    expect(find.text('Products'), findsWidgets);
    expect(find.text('Crop Protect'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('deactivating asks first and updates the list', (
    WidgetTester tester,
  ) async {
    await openSellerPortal(tester, size: const Size(320, 640));
    await openSellerTab(tester, 'products');
    await tapSellerKey(tester, 'seller_product_PRD-SYN-101');
    await tapSellerKey(tester, 'seller_product_toggle_status');
    await tapSellerKey(tester, 'seller_dialog_cancel');
    expect(find.text('Deactivate Product'), findsOneWidget);

    await tapSellerKey(tester, 'seller_product_toggle_status');
    await tapSellerKey(tester, 'seller_confirm_button');
    expect(find.text('Activate Product'), findsOneWidget);

    await tapSellerKey(tester, 'seller_page_back');
    expect(find.text('Inactive (2)'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('system back on another tab returns to Home', (
    WidgetTester tester,
  ) async {
    await openSellerPortal(tester);
    await openSellerTab(tester, 'products');
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(
      find.byKey(const Key('seller_navigation_home_selected')),
      findsOneWidget,
    );
  });
}
