import '../../../auth/domain/entities/seller_registration.dart';

enum SellerProductStatus { active, inactive }

class SellerProduct {
  SellerProduct({
    required this.id,
    required SellerProductDraft details,
    required this.status,
    required this.activePolicyCount,
    required this.updatedAt,
  }) : name = details.name,
       category = details.category,
       description = details.description,
       annualPremium = details.annualPremium,
       coverageAmount = details.coverageAmount,
       durationMonths = details.durationMonths,
       coveredEvents = List<String>.unmodifiable(details.coveredEvents),
       exclusions = List<String>.unmodifiable(details.exclusions),
       terms = details.terms;

  final String id;
  final String name;
  final InsuranceCategory category;
  final String description;
  final double annualPremium;
  final double coverageAmount;
  final int durationMonths;
  final List<String> coveredEvents;
  final List<String> exclusions;
  final String terms;
  final SellerProductStatus status;
  final int activePolicyCount;
  final DateTime updatedAt;

  bool get isActive => status == SellerProductStatus.active;

  /// Products that still back issued policies may only be deactivated.
  bool get canBeDeleted => activePolicyCount == 0;

  SellerProductDraft get details => SellerProductDraft(
    name: name,
    category: category,
    description: description,
    annualPremium: annualPremium,
    coverageAmount: coverageAmount,
    durationMonths: durationMonths,
    coveredEvents: coveredEvents,
    exclusions: exclusions,
    terms: terms,
  );
}

/// The product information an insurance company is allowed to write.
class SellerProductDraft {
  const SellerProductDraft({
    required this.name,
    required this.category,
    required this.description,
    required this.annualPremium,
    required this.coverageAmount,
    required this.durationMonths,
    required this.coveredEvents,
    required this.exclusions,
    required this.terms,
  });

  final String name;
  final InsuranceCategory category;
  final String description;
  final double annualPremium;
  final double coverageAmount;
  final int durationMonths;
  final List<String> coveredEvents;
  final List<String> exclusions;
  final String terms;
}
