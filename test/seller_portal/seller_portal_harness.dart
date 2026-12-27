import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:insurancex/app.dart';
import 'package:insurancex/core/navigation/app_routes.dart';
import 'package:insurancex/features/auth/domain/entities/account_role.dart';
import 'package:insurancex/features/auth/domain/entities/seller_authentication.dart';
import 'package:insurancex/features/auth/domain/entities/seller_registration.dart';

const SellerAccount approvedSeller = SellerAccount(
  companyName: 'Approved Assurance Ltd',
  businessEmail: 'approved@insurex.test',
  authoritativeRole: AccountRole.seller,
  registrationStatus: SellerRegistrationStatus.approved,
);

/// Opens the portal as an approved company on a phone-sized screen.
Future<void> openSellerPortal(
  WidgetTester tester, {
  Size size = const Size(390, 844),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(const InsureXApp());
  final NavigatorState navigator = tester.state<NavigatorState>(
    find.byType(Navigator).first,
  );
  unawaited(
    navigator.pushNamedAndRemoveUntil(
      AppRoutes.sellerDashboard,
      (Route<dynamic> route) => false,
      arguments: approvedSeller,
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> openSellerTab(WidgetTester tester, String tab) =>
    tapSellerKey(tester, 'seller_navigation_$tab');

Future<void> tapSellerKey(WidgetTester tester, String key) async {
  final Finder finder = find.byKey(Key(key));
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}
