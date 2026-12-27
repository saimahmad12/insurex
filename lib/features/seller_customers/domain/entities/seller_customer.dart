import '../../../auth/domain/entities/seller_registration.dart';

enum SellerCustomerPolicyStatus { active, expired }

class SellerCustomerPolicy {
  const SellerCustomerPolicy({
    required this.policyNumber,
    required this.productName,
    required this.category,
    required this.annualPremium,
    required this.coverageAmount,
    required this.startDate,
    required this.expiryDate,
    required this.status,
  });

  final String policyNumber;
  final String productName;
  final InsuranceCategory category;
  final double annualPremium;
  final double coverageAmount;
  final DateTime startDate;
  final DateTime expiryDate;
  final SellerCustomerPolicyStatus status;

  bool get isActive => status == SellerCustomerPolicyStatus.active;
}

class SellerCustomer {
  SellerCustomer({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.city,
    required this.maskedIdentityNumber,
    required this.isIdentityVerified,
    required List<SellerCustomerPolicy> policies,
  }) : policies = List<SellerCustomerPolicy>.unmodifiable(policies);

  final String id;
  final String fullName;
  final String email;
  final String phone;
  final String city;
  final String maskedIdentityNumber;
  final bool isIdentityVerified;
  final List<SellerCustomerPolicy> policies;

  List<SellerCustomerPolicy> get activePolicies => policies
      .where((SellerCustomerPolicy policy) => policy.isActive)
      .toList(growable: false);

  bool get hasActivePolicy =>
      policies.any((SellerCustomerPolicy policy) => policy.isActive);

  double get activePremium => activePolicies.fold<double>(
    0,
    (double total, SellerCustomerPolicy policy) => total + policy.annualPremium,
  );
}
