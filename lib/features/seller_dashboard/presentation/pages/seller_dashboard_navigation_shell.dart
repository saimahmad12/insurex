import 'package:flutter/material.dart';

import '../../application/controllers/seller_dashboard_navigation_controller.dart';
import '../widgets/seller_bottom_navigation.dart';

class SellerDashboardNavigationShell extends StatelessWidget {
  const SellerDashboardNavigationShell({
    required this.navigationController,
    required this.home,
    required this.onUnavailableDestination,
    this.destinations = const <SellerDashboardNavigationTab, Widget>{},
    super.key,
  });

  final SellerDashboardNavigationController navigationController;
  final Widget home;

  /// Pages for the tabs other than Home.
  final Map<SellerDashboardNavigationTab, Widget> destinations;
  final VoidCallback onUnavailableDestination;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: navigationController,
      builder: (BuildContext context, Widget? child) {
        final SellerDashboardNavigationTab selectedTab =
            navigationController.selectedTab;
        return PopScope<Object?>(
          canPop: false,
          onPopInvokedWithResult: (bool didPop, Object? result) {
            if (!didPop) {
              navigationController.selectTab(SellerDashboardNavigationTab.home);
            }
          },
          child: Scaffold(
            resizeToAvoidBottomInset: true,
            body: IndexedStack(
              index: selectedTab.index,
              children: <Widget>[
                for (final SellerDashboardNavigationTab tab
                    in SellerDashboardNavigationTab.values)
                  // Hidden tabs keep their state but stop animating.
                  TickerMode(
                    enabled: tab == selectedTab,
                    child: tab == SellerDashboardNavigationTab.home
                        ? home
                        : destinations[tab] ?? const SizedBox.shrink(),
                  ),
              ],
            ),
            bottomNavigationBar: SellerBottomNavigation(
              selectedTab: selectedTab,
              onSelected: (SellerDashboardNavigationTab tab) {
                if (!navigationController.selectTab(tab)) {
                  onUnavailableDestination();
                }
              },
            ),
          ),
        );
      },
    );
  }
}
