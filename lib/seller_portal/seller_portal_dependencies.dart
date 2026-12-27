import '../features/seller_dashboard/domain/repositories/seller_dashboard_repository.dart';
import '../features/seller_products/domain/repositories/seller_products_repository.dart';

/// Abstractions the seller portal needs. The app decides the implementations,
/// so mock repositories can be replaced by API ones without touching a page.
class SellerPortalDependencies {
  const SellerPortalDependencies({
    required this.dashboardRepository,
    required this.productsRepository,
  });

  final SellerDashboardRepository dashboardRepository;
  final SellerProductsRepository productsRepository;
}
