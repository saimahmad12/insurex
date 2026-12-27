import 'dart:async';

import 'package:flutter/material.dart';

import '../core/navigation/app_routes.dart';
import '../features/seller_applications/application/controllers/seller_applications_controller.dart';
import '../features/seller_applications/domain/entities/seller_application.dart';
import '../features/seller_applications/presentation/pages/seller_applications_page.dart';
import '../features/seller_claims/application/controllers/seller_claims_controller.dart';
import '../features/seller_claims/domain/entities/seller_claim.dart';
import '../features/seller_claims/presentation/pages/seller_claims_page.dart';
import '../features/seller_dashboard/application/controllers/seller_dashboard_controller.dart';
import '../features/seller_dashboard/application/controllers/seller_dashboard_navigation_controller.dart';
import '../features/seller_dashboard/domain/entities/seller_dashboard.dart';
import '../features/seller_dashboard/presentation/pages/seller_dashboard_navigation_shell.dart';
import '../features/seller_dashboard/presentation/pages/seller_dashboard_page.dart';
import '../features/seller_dashboard/presentation/widgets/seller_dashboard_summary_grid.dart';
import '../features/seller_notifications/application/controllers/seller_notifications_controller.dart';
import '../features/seller_products/application/controllers/seller_products_controller.dart';
import '../features/seller_products/domain/entities/seller_product.dart';
import '../features/seller_products/presentation/pages/seller_products_page.dart';
import '../features/seller_profile/application/controllers/seller_profile_controller.dart';
import '../features/seller_profile/domain/entities/seller_company_profile.dart';
import '../features/seller_profile/presentation/pages/seller_profile_page.dart';
import '../features/seller_profile/presentation/widgets/seller_menu_card.dart';
import 'seller_portal_dependencies.dart';
import 'seller_portal_messenger.dart';

/// Hosts the bottom navigation tabs of the insurance company portal.
class SellerPortalHome extends StatefulWidget {
  const SellerPortalHome({
    required this.account,
    required this.dependencies,
    super.key,
  });

  final SellerDashboardAccount? account;
  final SellerPortalDependencies dependencies;

  @override
  State<SellerPortalHome> createState() => _SellerPortalHomeState();
}

class _SellerPortalHomeState extends State<SellerPortalHome> {
  late final SellerDashboardController _dashboardController;
  late final SellerDashboardNavigationController _navigationController;
  late final SellerProductsController _productsController;

  late final SellerApplicationsController _applicationsController;

  late final SellerClaimsController _claimsController;

  late final SellerNotificationsController _notificationsController;

  late final SellerProfileController _profileController;

  @override
  void initState() {
    super.initState();
    final SellerPortalDependencies dependencies = widget.dependencies;
    _dashboardController = SellerDashboardController(
      repository: dependencies.dashboardRepository,
      account: widget.account,
    );
    _productsController = SellerProductsController(
      repository: dependencies.productsRepository,
    );
    _applicationsController = SellerApplicationsController(
      repository: dependencies.applicationsRepository,
    );
    _claimsController = SellerClaimsController(
      repository: dependencies.claimsRepository,
    );
    _notificationsController = SellerNotificationsController(
      repository: dependencies.notificationsRepository,
    );
    _profileController = SellerProfileController(
      repository: dependencies.profileRepository,
      sessionRepository: dependencies.sessionRepository,
      businessEmail: widget.account?.businessEmail ?? '',
    );
    _navigationController = SellerDashboardNavigationController(
      availableTabs: <SellerDashboardNavigationTab>{
        SellerDashboardNavigationTab.home,
        if (widget.account?.isApproved ??
            false) ...<SellerDashboardNavigationTab>{
          SellerDashboardNavigationTab.products,
          SellerDashboardNavigationTab.profile,
          SellerDashboardNavigationTab.claims,
          SellerDashboardNavigationTab.applications,
        },
      },
    )..addListener(_loadSelectedTab);
    unawaited(_dashboardController.loadDashboard());
    if (widget.account?.isApproved ?? false) {
      unawaited(_notificationsController.load());
    }
  }

  @override
  void dispose() {
    _navigationController.dispose();
    _dashboardController.dispose();
    _productsController.dispose();
    _profileController.dispose();
    _notificationsController.dispose();
    _claimsController.dispose();
    _applicationsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SellerDashboardNavigationShell(
      navigationController: _navigationController,
      onUnavailableDestination: _showUnavailable,
      home: AnimatedBuilder(
        animation: _notificationsController,
        builder: (BuildContext context, Widget? child) => SellerDashboardPage(
          controller: _dashboardController,
          onNotifications: () =>
              unawaited(_open(AppRoutes.sellerNotifications)),
          onReturnToLogin: _returnToLogin,
          onMetricPressed: _openMetric,
          unreadNotificationCount: _notificationsController.unreadCount,
        ),
      ),
      destinations: <SellerDashboardNavigationTab, Widget>{
        SellerDashboardNavigationTab.profile: SellerProfilePage(
          controller: _profileController,
          menuItems: _profileMenu,
          onEdit: (SellerCompanyProfile profile) =>
              _open(AppRoutes.sellerProfileEdit, arguments: profile),
          onLoggedOut: _returnToLogin,
        ),
        SellerDashboardNavigationTab.claims: SellerClaimsPage(
          controller: _claimsController,
          onClaimPressed: (SellerClaim claim) =>
              _open(AppRoutes.sellerClaimDetails, arguments: claim.id),
        ),
        SellerDashboardNavigationTab.applications: SellerApplicationsPage(
          controller: _applicationsController,
          onApplicationPressed: (SellerApplication application) => _open(
            AppRoutes.sellerApplicationReview,
            arguments: application.id,
          ),
        ),
        SellerDashboardNavigationTab.products: SellerProductsPage(
          controller: _productsController,
          onAddProduct: () => _open(AppRoutes.sellerProductForm),
          onProductPressed: (SellerProduct product) =>
              _open(AppRoutes.sellerProductDetails, arguments: product.id),
        ),
      },
    );
  }

  List<SellerMenuItem> get _profileMenu => <SellerMenuItem>[
    _menuItem(
      'customers',
      'Customers',
      Icons.groups_outlined,
      AppRoutes.sellerCustomers,
    ),
    _menuItem(
      'reports',
      'Reports & Analytics',
      Icons.insights_outlined,
      AppRoutes.sellerReports,
    ),
    _menuItem(
      'password',
      'Change Password',
      Icons.lock_outline_rounded,
      AppRoutes.sellerChangePassword,
    ),
    _menuItem(
      'help',
      'Help and Support',
      Icons.help_outline_rounded,
      AppRoutes.helpSupport,
    ),
    _menuItem(
      'privacy',
      'Privacy Policy',
      Icons.privacy_tip_outlined,
      AppRoutes.privacyPolicy,
    ),
    _menuItem(
      'terms',
      'Terms and Conditions',
      Icons.description_outlined,
      AppRoutes.termsAndConditions,
    ),
  ];

  SellerMenuItem _menuItem(
    String name,
    String label,
    IconData icon,
    String route,
  ) {
    return SellerMenuItem(
      name: name,
      label: label,
      icon: icon,
      onPressed: () => Navigator.of(context).pushNamed(route),
    );
  }

  /// Opens a route and refreshes the current tab once it closes.
  Future<void> _open(String route, {Object? arguments}) async {
    await Navigator.of(context).pushNamed(route, arguments: arguments);
    if (mounted) {
      _loadSelectedTab();
    }
  }

  void _loadSelectedTab() {
    unawaited(switch (_navigationController.selectedTab) {
      SellerDashboardNavigationTab.home => _refreshHome(),
      SellerDashboardNavigationTab.products => _productsController.load(),
      SellerDashboardNavigationTab.profile => _profileController.load(),
      SellerDashboardNavigationTab.claims => _claimsController.load(),
      SellerDashboardNavigationTab.applications =>
        _applicationsController.load(),
    });
  }

  Future<void> _refreshHome() => Future.wait(<Future<void>>[
    _dashboardController.refreshDashboard(),
    _notificationsController.load(),
  ]);

  void _openMetric(SellerSummaryMetric metric) {
    switch (metric) {
      case SellerSummaryMetric.activeProducts:
        _navigationController.selectTab(SellerDashboardNavigationTab.products);
      case SellerSummaryMetric.pendingApplications:
        _navigationController.selectTab(
          SellerDashboardNavigationTab.applications,
        );
      case SellerSummaryMetric.activePolicies:
        unawaited(_open(AppRoutes.sellerCustomers));
      case SellerSummaryMetric.openClaims:
        _openClaims(SellerClaimFilter.open);
      case SellerSummaryMetric.pendingSettlements:
        _openClaims(SellerClaimFilter.toSettle);
      case SellerSummaryMetric.premiumCollected:
        unawaited(_open(AppRoutes.sellerReports));
    }
  }

  void _openClaims(SellerClaimFilter filter) {
    _claimsController.changeFilter(filter);
    _navigationController.selectTab(SellerDashboardNavigationTab.claims);
  }

  void _showUnavailable() {
    showSellerPortalMessage(
      context,
      'Available after your company account is approved.',
    );
  }

  void _returnToLogin() {
    Navigator.of(context).pushNamedAndRemoveUntil(
      AppRoutes.sellerLogin,
      (Route<dynamic> route) => false,
    );
  }
}
