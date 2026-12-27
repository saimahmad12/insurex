import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/navigation/app_routes.dart';
import '../features/auth/application/validators/seller_auth_validator.dart';
import '../features/auth/domain/entities/account_role.dart';
import '../features/auth/domain/entities/seller_authentication.dart';
import '../features/auth/domain/entities/seller_registration.dart';
import '../features/profile/application/controllers/security_settings_controller.dart';
import '../features/profile/presentation/pages/change_password_page.dart';
import '../features/seller_applications/application/controllers/seller_application_review_controller.dart';
import '../features/seller_applications/presentation/pages/seller_application_review_page.dart';
import '../features/seller_claims/application/controllers/seller_claim_details_controller.dart';
import '../features/seller_claims/presentation/pages/seller_claim_details_page.dart';
import '../features/seller_customers/application/controllers/seller_customer_details_controller.dart';
import '../features/seller_customers/application/controllers/seller_customers_controller.dart';
import '../features/seller_customers/domain/entities/seller_customer.dart';
import '../features/seller_customers/presentation/pages/seller_customer_details_page.dart';
import '../features/seller_customers/presentation/pages/seller_customers_page.dart';
import '../features/seller_dashboard/domain/entities/seller_dashboard.dart';
import '../features/seller_notifications/application/controllers/seller_notifications_controller.dart';
import '../features/seller_notifications/domain/entities/seller_notification.dart';
import '../features/seller_notifications/presentation/pages/seller_notifications_page.dart';
import '../features/seller_products/application/controllers/seller_product_details_controller.dart';
import '../features/seller_products/application/controllers/seller_product_form_controller.dart';
import '../features/seller_products/application/validators/seller_product_validator.dart';
import '../features/seller_products/domain/entities/seller_product.dart';
import '../features/seller_products/presentation/pages/seller_product_details_page.dart';
import '../features/seller_products/presentation/pages/seller_product_form_page.dart';
import '../features/seller_profile/application/controllers/seller_profile_edit_controller.dart';
import '../features/seller_profile/domain/entities/seller_company_profile.dart';
import '../features/seller_profile/presentation/pages/seller_profile_edit_page.dart';
import '../features/seller_reports/application/controllers/seller_reports_controller.dart';
import '../features/seller_reports/presentation/pages/seller_reports_page.dart';
import '../features/seller_shared/presentation/widgets/seller_state_view.dart';
import 'controller_scope.dart';
import 'seller_portal_dependencies.dart';
import 'seller_portal_home.dart';
import 'seller_portal_messenger.dart';

/// Builds every route of the insurance company portal.
class SellerPortalRoutes {
  const SellerPortalRoutes(this._dependencies);

  final SellerPortalDependencies _dependencies;

  Map<String, WidgetBuilder> build() => <String, WidgetBuilder>{
    AppRoutes.sellerDashboard: _dashboard,
    AppRoutes.sellerProductDetails: _productDetails,
    AppRoutes.sellerProductForm: _productForm,
    AppRoutes.sellerProfileEdit: _profileEdit,
    AppRoutes.sellerChangePassword: _changePassword,
    AppRoutes.sellerNotifications: _notifications,
    AppRoutes.sellerReports: _reports,
    AppRoutes.sellerCustomerDetails: _customerDetails,
    AppRoutes.sellerCustomers: _customers,
    AppRoutes.sellerClaimDetails: _claimDetails,
    AppRoutes.sellerApplicationReview: _applicationReview,
  };

  Widget _dashboard(BuildContext context) {
    final SellerAccount? account = _argument<SellerAccount>(context);
    return SellerPortalHome(
      dependencies: _dependencies,
      account: account == null
          ? null
          : SellerDashboardAccount(
              companyName: account.companyName,
              businessEmail: account.businessEmail,
              status:
                  account.authoritativeRole == AccountRole.seller &&
                      account.registrationStatus ==
                          SellerRegistrationStatus.approved
                  ? SellerDashboardAccountStatus.approved
                  : SellerDashboardAccountStatus.notApproved,
            ),
    );
  }

  Widget _productDetails(BuildContext context) {
    final String productId = _argument<String>(context) ?? '';
    return ControllerScope<SellerProductDetailsController>(
      create: () {
        final SellerProductDetailsController controller =
            SellerProductDetailsController(
              repository: _dependencies.productsRepository,
              productId: productId,
            );
        unawaited(controller.load());
        return controller;
      },
      builder:
          (BuildContext context, SellerProductDetailsController controller) {
            return SellerProductDetailsPage(
              controller: controller,
              onBack: () => Navigator.of(context).pop(),
              onEdit: (SellerProduct product) async {
                final Object? saved = await Navigator.of(
                  context,
                ).pushNamed(AppRoutes.sellerProductForm, arguments: product);
                if (saved is SellerProduct && context.mounted) {
                  await controller.load();
                }
              },
              onDeleted: () {
                showSellerPortalMessage(context, 'Product deleted.');
                Navigator.of(context).pop();
              },
            );
          },
    );
  }

  Widget _productForm(BuildContext context) {
    final SellerProduct? product = _argument<SellerProduct>(context);
    return ControllerScope<SellerProductFormController>(
      create: () => SellerProductFormController(
        repository: _dependencies.productsRepository,
        validator: const SellerProductValidator(),
        originalProduct: product,
      ),
      builder: (BuildContext context, SellerProductFormController controller) {
        return SellerProductFormPage(
          controller: controller,
          onBack: () => Navigator.of(context).pop(),
          onSaved: (SellerProduct saved) {
            showSellerPortalMessage(
              context,
              controller.isEditing ? 'Product updated.' : 'Product created.',
            );
            Navigator.of(context).pop(saved);
          },
        );
      },
    );
  }

  Widget _applicationReview(BuildContext context) {
    final String applicationId = _argument<String>(context) ?? '';
    return ControllerScope<SellerApplicationReviewController>(
      create: () {
        final SellerApplicationReviewController controller =
            SellerApplicationReviewController(
              repository: _dependencies.applicationsRepository,
              applicationId: applicationId,
            );
        unawaited(controller.load());
        return controller;
      },
      builder:
          (BuildContext context, SellerApplicationReviewController controller) {
            return SellerApplicationReviewPage(
              controller: controller,
              onBack: () => Navigator.of(context).pop(),
              onDecisionSaved: (String message) =>
                  _showIfMounted(context, message),
            );
          },
    );
  }

  static void _showIfMounted(BuildContext context, String message) {
    if (context.mounted) {
      showSellerPortalMessage(context, message);
    }
  }

  Widget _claimDetails(BuildContext context) {
    final String claimId = _argument<String>(context) ?? '';
    return ControllerScope<SellerClaimDetailsController>(
      create: () {
        final SellerClaimDetailsController controller =
            SellerClaimDetailsController(
              repository: _dependencies.claimsRepository,
              claimId: claimId,
            );
        unawaited(controller.load());
        return controller;
      },
      builder: (BuildContext context, SellerClaimDetailsController controller) {
        return SellerClaimDetailsPage(
          controller: controller,
          onBack: () => Navigator.of(context).pop(),
          onSettled: () => _showIfMounted(context, 'Claim settled.'),
          onCopyTransactionHash: (String hash) async {
            await Clipboard.setData(ClipboardData(text: hash));
            if (context.mounted) {
              _showIfMounted(context, 'Transaction hash copied.');
            }
          },
        );
      },
    );
  }

  Widget _customers(BuildContext context) {
    return ControllerScope<SellerCustomersController>(
      create: () {
        final SellerCustomersController controller = SellerCustomersController(
          repository: _dependencies.customersRepository,
        );
        unawaited(controller.load());
        return controller;
      },
      builder: (BuildContext context, SellerCustomersController controller) {
        return SellerCustomersPage(
          controller: controller,
          onBack: () => Navigator.of(context).pop(),
          onCustomerPressed: (SellerCustomer customer) {
            Navigator.of(context).pushNamed(
              AppRoutes.sellerCustomerDetails,
              arguments: customer.id,
            );
          },
        );
      },
    );
  }

  Widget _customerDetails(BuildContext context) {
    final String customerId = _argument<String>(context) ?? '';
    return ControllerScope<SellerCustomerDetailsController>(
      create: () {
        final SellerCustomerDetailsController controller =
            SellerCustomerDetailsController(
              repository: _dependencies.customersRepository,
              customerId: customerId,
            );
        unawaited(controller.load());
        return controller;
      },
      builder:
          (BuildContext context, SellerCustomerDetailsController controller) {
            return SellerCustomerDetailsPage(
              controller: controller,
              onBack: () => Navigator.of(context).pop(),
            );
          },
    );
  }

  Widget _reports(BuildContext context) {
    return ControllerScope<SellerReportsController>(
      create: () {
        final SellerReportsController controller = SellerReportsController(
          repository: _dependencies.reportsRepository,
        );
        unawaited(controller.load());
        return controller;
      },
      builder: (BuildContext context, SellerReportsController controller) {
        return SellerReportsPage(
          controller: controller,
          onBack: () => Navigator.of(context).pop(),
        );
      },
    );
  }

  Widget _notifications(BuildContext context) {
    return ControllerScope<SellerNotificationsController>(
      create: () {
        final SellerNotificationsController controller =
            SellerNotificationsController(
              repository: _dependencies.notificationsRepository,
            );
        unawaited(controller.load());
        return controller;
      },
      builder:
          (BuildContext context, SellerNotificationsController controller) {
            return SellerNotificationsPage(
              controller: controller,
              onBack: () => Navigator.of(context).pop(),
              onNotificationPressed: (SellerNotification notification) {
                unawaited(controller.markAsRead(notification));
                final String? route = switch (notification.type) {
                  SellerNotificationType.application =>
                    AppRoutes.sellerApplicationReview,
                  SellerNotificationType.claim => AppRoutes.sellerClaimDetails,
                  SellerNotificationType.account => null,
                };
                if (route != null && notification.recordId != null) {
                  Navigator.of(
                    context,
                  ).pushNamed(route, arguments: notification.recordId);
                }
              },
              onMarkAllAsRead: () async {
                if (!await controller.markAllAsRead() && context.mounted) {
                  _showIfMounted(
                    context,
                    'Unable to update notifications. Please try again.',
                  );
                }
              },
            );
          },
    );
  }

  /// The page disposes its own controller, so no scope is needed.
  Widget _changePassword(BuildContext context) {
    return ChangePasswordPage(
      controller: SecuritySettingsController(
        repository: _dependencies.securityRepository,
        authSessionRepository: _dependencies.sessionRepository,
      ),
      onBack: () => Navigator.of(context).pop(),
      onPasswordChanged: () => Navigator.of(context).pushNamedAndRemoveUntil(
        AppRoutes.sellerLogin,
        (Route<dynamic> route) => false,
      ),
    );
  }

  Widget _profileEdit(BuildContext context) {
    final SellerCompanyProfile? profile = _argument<SellerCompanyProfile>(
      context,
    );
    if (profile == null) {
      return const Scaffold(
        body: SellerMessageView(
          icon: Icons.business_outlined,
          title: 'Profile unavailable',
          message: 'Open this page from the company profile.',
        ),
      );
    }
    return ControllerScope<SellerProfileEditController>(
      create: () => SellerProfileEditController(
        repository: _dependencies.profileRepository,
        validator: const SellerAuthValidator(),
        profile: profile,
      ),
      builder: (BuildContext context, SellerProfileEditController controller) {
        return SellerProfileEditPage(
          controller: controller,
          onBack: () => Navigator.of(context).pop(),
          onSaved: () {
            showSellerPortalMessage(context, 'Contact details updated.');
            Navigator.of(context).pop();
          },
        );
      },
    );
  }

  static T? _argument<T extends Object>(BuildContext context) {
    final Object? arguments = ModalRoute.of(context)?.settings.arguments;
    return arguments is T ? arguments : null;
  }
}
