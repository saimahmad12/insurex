import '../../../auth/domain/entities/seller_registration.dart';

enum SellerApplicationReviewStatus {
  awaitingReview,
  documentsRequired,
  approved,
  rejected,
}

class SellerApplicationDocument {
  const SellerApplicationDocument({
    required this.name,
    required this.isVerified,
  });

  final String name;
  final bool isVerified;
}

class SellerApplication {
  SellerApplication({
    required this.id,
    required this.applicantName,
    required this.applicantEmail,
    required this.applicantPhone,
    required this.applicantCity,
    required this.maskedIdentityNumber,
    required this.isIdentityVerified,
    required this.productId,
    required this.productName,
    required this.category,
    required this.annualPremium,
    required this.coverageAmount,
    required this.durationMonths,
    required this.isPremiumPaid,
    required this.submittedAt,
    required this.status,
    required List<SellerApplicationDocument> documents,
    this.decisionReason,
    this.decidedAt,
  }) : documents = List<SellerApplicationDocument>.unmodifiable(documents);

  final String id;
  final String applicantName;
  final String applicantEmail;
  final String applicantPhone;
  final String applicantCity;
  final String maskedIdentityNumber;
  final bool isIdentityVerified;
  final String productId;
  final String productName;
  final InsuranceCategory category;
  final double annualPremium;
  final double coverageAmount;
  final int durationMonths;
  final bool isPremiumPaid;
  final DateTime submittedAt;
  final SellerApplicationReviewStatus status;
  final List<SellerApplicationDocument> documents;
  final String? decisionReason;
  final DateTime? decidedAt;

  bool get isOpen =>
      status == SellerApplicationReviewStatus.awaitingReview ||
      status == SellerApplicationReviewStatus.documentsRequired;

  /// Reasons that currently prevent this application from being approved.
  List<String> get approvalBlockers => <String>[
    if (!isIdentityVerified) 'The applicant identity is not verified.',
    if (!isPremiumPaid) 'The premium payment is not confirmed.',
    if (documents.any((SellerApplicationDocument item) => !item.isVerified))
      'Some documents are not verified.',
  ];

  bool get canBeApproved => isOpen && approvalBlockers.isEmpty;

  bool get canRequestDocuments =>
      status == SellerApplicationReviewStatus.awaitingReview;

  SellerApplication withDecision({
    required SellerApplicationReviewStatus status,
    required DateTime decidedAt,
    String? reason,
  }) {
    return SellerApplication(
      id: id,
      applicantName: applicantName,
      applicantEmail: applicantEmail,
      applicantPhone: applicantPhone,
      applicantCity: applicantCity,
      maskedIdentityNumber: maskedIdentityNumber,
      isIdentityVerified: isIdentityVerified,
      productId: productId,
      productName: productName,
      category: category,
      annualPremium: annualPremium,
      coverageAmount: coverageAmount,
      durationMonths: durationMonths,
      isPremiumPaid: isPremiumPaid,
      submittedAt: submittedAt,
      status: status,
      documents: documents,
      decisionReason: reason,
      decidedAt: decidedAt,
    );
  }
}
