import '../features/profile/domain/repositories/auth_session_repository.dart';
import '../features/profile/domain/repositories/security_repository.dart';
import '../features/seller_applications/domain/repositories/seller_applications_repository.dart';
import '../features/seller_claims/domain/repositories/seller_claims_repository.dart';
import '../features/seller_customers/domain/repositories/seller_customers_reader.dart';
import '../features/seller_dashboard/domain/repositories/seller_dashboard_repository.dart';
import '../features/seller_notifications/domain/repositories/seller_notifications_repository.dart';
import '../features/seller_products/domain/repositories/seller_products_repository.dart';
import '../features/seller_profile/domain/repositories/seller_profile_repository.dart';
import '../features/seller_reports/domain/repositories/seller_reports_reader.dart';

/// Abstractions the seller portal needs. The app decides the implementations,
/// so mock repositories can be replaced by API ones without touching a page.
class SellerPortalDependencies {
  const SellerPortalDependencies({
    required this.dashboardRepository,
    required this.productsRepository,
    required this.applicationsRepository,
    required this.claimsRepository,
    required this.customersRepository,
    required this.reportsRepository,
    required this.notificationsRepository,
    required this.profileRepository,
    required this.sessionRepository,
    required this.securityRepository,
  });

  final SellerDashboardRepository dashboardRepository;
  final SellerProductsRepository productsRepository;
  final SellerApplicationsRepository applicationsRepository;
  final SellerClaimsRepository claimsRepository;
  final SellerCustomersReader customersRepository;
  final SellerReportsReader reportsRepository;
  final SellerNotificationsRepository notificationsRepository;
  final SellerProfileRepository profileRepository;
  final AuthSessionRepository sessionRepository;
  final SecurityRepository securityRepository;
}
