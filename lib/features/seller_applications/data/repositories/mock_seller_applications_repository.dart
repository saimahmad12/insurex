import '../../../auth/domain/entities/seller_registration.dart';
import '../../domain/entities/seller_application.dart';
import '../../domain/repositories/seller_applications_repository.dart';

class MockSellerApplicationsRepository implements SellerApplicationsRepository {
  MockSellerApplicationsRepository({
    this.delay = const Duration(milliseconds: 500),
    this.shouldFail = false,
    this.onApproved,
    List<SellerApplication>? initialApplications,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now {
    _applications = <SellerApplication>[
      ...initialApplications ?? _defaultApplications(_clock()),
    ];
  }

  final Duration delay;

  /// Stands in for the backend issuing a policy after approval.
  final Future<void> Function(SellerApplication application)? onApproved;
  final DateTime Function() _clock;
  late final List<SellerApplication> _applications;
  bool shouldFail;

  @override
  Future<List<SellerApplication>> getApplications() async {
    await _respond();
    return List<SellerApplication>.unmodifiable(_applications);
  }

  @override
  Future<SellerApplication?> getApplicationById(String applicationId) async {
    await _respond();
    final int index = _indexOf(applicationId);
    return index < 0 ? null : _applications[index];
  }

  @override
  Future<SellerApplication> approve(String applicationId) async {
    final SellerApplication approved = await _decide(
      applicationId,
      status: SellerApplicationReviewStatus.approved,
      isAllowed: (SellerApplication item) => item.canBeApproved,
    );
    await onApproved?.call(approved);
    return approved;
  }

  @override
  Future<SellerApplication> reject(
    String applicationId, {
    required String reason,
  }) {
    return _decide(
      applicationId,
      status: SellerApplicationReviewStatus.rejected,
      reason: reason,
      isAllowed: (SellerApplication item) => item.isOpen,
    );
  }

  @override
  Future<SellerApplication> requestDocuments(
    String applicationId, {
    required String reason,
  }) {
    return _decide(
      applicationId,
      status: SellerApplicationReviewStatus.documentsRequired,
      reason: reason,
      isAllowed: (SellerApplication item) => item.canRequestDocuments,
    );
  }

  Future<SellerApplication> _decide(
    String applicationId, {
    required SellerApplicationReviewStatus status,
    required bool Function(SellerApplication application) isAllowed,
    String? reason,
  }) async {
    await _respond();
    final int index = _indexOf(applicationId);
    if (index < 0 || !isAllowed(_applications[index])) {
      throw StateError('This decision is not allowed for $applicationId.');
    }
    return _applications[index] = _applications[index].withDecision(
      status: status,
      reason: reason,
      decidedAt: _clock(),
    );
  }

  int _indexOf(String applicationId) => _applications.indexWhere(
    (SellerApplication application) => application.id == applicationId,
  );

  Future<void> _respond() async {
    if (delay > Duration.zero) {
      await Future<void>.delayed(delay);
    }
    if (shouldFail) {
      throw StateError('Synthetic seller applications failure.');
    }
  }

  static List<SellerApplication> _defaultApplications(DateTime now) {
    const List<SellerApplicationDocument> verified =
        <SellerApplicationDocument>[
          SellerApplicationDocument(name: 'CNIC front', isVerified: true),
          SellerApplicationDocument(name: 'CNIC back', isVerified: true),
        ];
    return <SellerApplication>[
      SellerApplication(
        id: 'APP-SYN-1048',
        applicantName: 'Ayesha Rahman',
        applicantEmail: 'ayesha@example.test',
        applicantPhone: '+92 300 0000048',
        applicantCity: 'Lahore',
        maskedIdentityNumber: '*****-*****48-*',
        isIdentityVerified: true,
        productId: 'PRD-SYN-101',
        productName: 'Secure Health Plus',
        category: InsuranceCategory.health,
        annualPremium: 48000,
        coverageAmount: 1500000,
        durationMonths: 12,
        isPremiumPaid: true,
        submittedAt: now.subtract(const Duration(hours: 5)),
        status: SellerApplicationReviewStatus.awaitingReview,
        documents: verified,
      ),
      SellerApplication(
        id: 'APP-SYN-1047',
        applicantName: 'Hamza Iqbal',
        applicantEmail: 'hamza@example.test',
        applicantPhone: '+92 300 0000047',
        applicantCity: 'Karachi',
        maskedIdentityNumber: '*****-*****47-*',
        isIdentityVerified: true,
        productId: 'PRD-SYN-102',
        productName: 'DriveGuard Comprehensive',
        category: InsuranceCategory.vehicle,
        annualPremium: 62000,
        coverageAmount: 2800000,
        durationMonths: 12,
        isPremiumPaid: true,
        submittedAt: now.subtract(const Duration(days: 2)),
        status: SellerApplicationReviewStatus.documentsRequired,
        documents: const <SellerApplicationDocument>[
          SellerApplicationDocument(name: 'CNIC front', isVerified: true),
          SellerApplicationDocument(
            name: 'Vehicle registration',
            isVerified: false,
          ),
        ],
        decisionReason: 'Please upload a clear vehicle registration book.',
        decidedAt: now.subtract(const Duration(days: 1)),
      ),
      SellerApplication(
        id: 'APP-SYN-1045',
        applicantName: 'Nadia Yousaf',
        applicantEmail: 'nadia@example.test',
        applicantPhone: '+92 300 0000045',
        applicantCity: 'Islamabad',
        maskedIdentityNumber: '*****-*****45-*',
        isIdentityVerified: false,
        productId: 'PRD-SYN-104',
        productName: 'HomeSafe Property Cover',
        category: InsuranceCategory.property,
        annualPremium: 55000,
        coverageAmount: 8000000,
        durationMonths: 12,
        isPremiumPaid: false,
        submittedAt: now.subtract(const Duration(days: 3)),
        status: SellerApplicationReviewStatus.awaitingReview,
        documents: verified,
      ),
      SellerApplication(
        id: 'APP-SYN-1046',
        applicantName: 'Sara Khan',
        applicantEmail: 'sara@example.test',
        applicantPhone: '+92 300 0000046',
        applicantCity: 'Multan',
        maskedIdentityNumber: '*****-*****46-*',
        isIdentityVerified: true,
        productId: 'PRD-SYN-103',
        productName: 'Family Life Shield',
        category: InsuranceCategory.life,
        annualPremium: 36000,
        coverageAmount: 5000000,
        durationMonths: 12,
        isPremiumPaid: true,
        submittedAt: now.subtract(const Duration(days: 9)),
        status: SellerApplicationReviewStatus.approved,
        documents: verified,
        decidedAt: now.subtract(const Duration(days: 8)),
      ),
      SellerApplication(
        id: 'APP-SYN-1041',
        applicantName: 'Imran Shah',
        applicantEmail: 'imran@example.test',
        applicantPhone: '+92 300 0000041',
        applicantCity: 'Peshawar',
        maskedIdentityNumber: '*****-*****41-*',
        isIdentityVerified: true,
        productId: 'PRD-SYN-102',
        productName: 'DriveGuard Comprehensive',
        category: InsuranceCategory.vehicle,
        annualPremium: 62000,
        coverageAmount: 2800000,
        durationMonths: 12,
        isPremiumPaid: true,
        submittedAt: now.subtract(const Duration(days: 15)),
        status: SellerApplicationReviewStatus.rejected,
        documents: verified,
        decisionReason: 'The vehicle is older than the accepted limit.',
        decidedAt: now.subtract(const Duration(days: 13)),
      ),
    ];
  }
}
