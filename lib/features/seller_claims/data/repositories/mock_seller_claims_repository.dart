import '../../../auth/domain/entities/seller_registration.dart';
import '../../../claims/domain/entities/ai_verification_result.dart';
import '../../../claims/domain/entities/blockchain_claim_record.dart';
import '../../domain/entities/seller_claim.dart';
import '../../domain/repositories/seller_claims_repository.dart';
import '../../domain/services/seller_claim_auto_decision.dart';

class MockSellerClaimsRepository implements SellerClaimsRepository {
  MockSellerClaimsRepository({
    this.delay = const Duration(milliseconds: 500),
    this.shouldFail = false,
    List<SellerClaim>? initialClaims,
    SellerClaimAutoDecision autoDecision = const SellerClaimAutoDecision(),
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now {
    // Stands in for the backend, which decides once the AI score is known.
    _claims = (initialClaims ?? _defaultClaims(_clock()))
        .map(autoDecision.apply)
        .toList();
  }

  final Duration delay;
  final DateTime Function() _clock;
  late final List<SellerClaim> _claims;
  bool shouldFail;

  @override
  Future<List<SellerClaim>> getClaims() async {
    await _respond();
    return List<SellerClaim>.unmodifiable(_claims);
  }

  @override
  Future<SellerClaim?> getClaimById(String claimId) async {
    await _respond();
    final int index = _indexOf(claimId);
    return index < 0 ? null : _claims[index];
  }

  @override
  Future<SellerClaim> settle(String claimId) {
    return _update(
      claimId,
      isAllowed: (SellerClaim claim) => claim.canBeSettled,
      update: (SellerClaim claim) => claim.copyWith(
        status: SellerClaimReviewStatus.settled,
        settledAt: _clock(),
      ),
    );
  }

  Future<SellerClaim> _update(
    String claimId, {
    required bool Function(SellerClaim claim) isAllowed,
    required SellerClaim Function(SellerClaim claim) update,
  }) async {
    await _respond();
    final int index = _indexOf(claimId);
    if (index < 0 || !isAllowed(_claims[index])) {
      throw StateError('This action is not allowed for claim $claimId.');
    }
    // A changed claim must be anchored on the ledger again.
    return _claims[index] = update(_claims[index]).copyWith(
      blockchainRecord: const BlockchainClaimRecord(
        status: BlockchainRecordStatus.verificationPending,
        verificationStatus: 'Waiting for ledger confirmation',
      ),
    );
  }

  int _indexOf(String claimId) =>
      _claims.indexWhere((SellerClaim claim) => claim.id == claimId);

  Future<void> _respond() async {
    if (delay > Duration.zero) {
      await Future<void>.delayed(delay);
    }
    if (shouldFail) {
      throw StateError('Synthetic seller claims failure.');
    }
  }

  static List<SellerClaim> _defaultClaims(DateTime now) {
    DateTime daysAgo(int days) => now.subtract(Duration(days: days));

    SellerClaim claim({
      required String id,
      required String policyNumber,
      required String holder,
      required String product,
      required InsuranceCategory category,
      required String description,
      required int submittedDaysAgo,
      required double amount,
      required double coverage,
      required Map<String, EvidenceClassification?> files,
      int? riskScore,
      int confidence = 90,
      List<String> issues = const <String>[],
      int? settledDaysAgo,
    }) {
      final Set<EvidenceClassification> found = files.values
          .whereType<EvidenceClassification>()
          .toSet();
      final SellerClaim submitted = SellerClaim(
        id: id,
        policyNumber: policyNumber,
        policyHolderName: holder,
        productName: product,
        category: category,
        incidentDescription: description,
        incidentDate: daysAgo(submittedDaysAgo + 2),
        submittedAt: daysAgo(submittedDaysAgo),
        claimedAmount: amount,
        coverageAmount: coverage,
        status: SellerClaimReviewStatus.underReview,
        evidence: <SellerClaimEvidence>[
          for (final MapEntry<String, EvidenceClassification?> file
              in files.entries)
            SellerClaimEvidence(
              fileName: file.key,
              uploadedAt: daysAgo(submittedDaysAgo),
              classification: file.value,
            ),
        ],
        aiResult: riskScore == null
            ? null
            : AiVerificationResult(
                classification: found.firstWhere(
                  (EvidenceClassification item) =>
                      item != EvidenceClassification.authentic,
                  orElse: () => EvidenceClassification.authentic,
                ),
                fraudRiskScore: riskScore,
                confidenceScore: confidence,
                detectedIssues: issues,
                requiresManualReview: false,
                modelVersion: 'synthetic-vision-1.0',
                analysisTimestamp: daysAgo(
                  submittedDaysAgo,
                ).add(const Duration(minutes: 5)),
                analysedImageCount: files.length,
              ),
        blockchainRecord: riskScore == null
            ? const BlockchainClaimRecord(
                status: BlockchainRecordStatus.verificationPending,
                verificationStatus: 'Waiting for ledger confirmation',
              )
            : BlockchainClaimRecord(
                status: BlockchainRecordStatus.secured,
                verificationStatus: 'Synthetic demo record',
                transactionHash: 'demo-tx-${id.toLowerCase()}',
                recordedAt: daysAgo(submittedDaysAgo),
              ),
      );
      return settledDaysAgo == null
          ? submitted
          : const SellerClaimAutoDecision()
                .apply(submitted)
                .copyWith(
                  status: SellerClaimReviewStatus.settled,
                  settledAt: daysAgo(settledDaysAgo),
                );
    }

    return <SellerClaim>[
      claim(
        id: 'CLM-SYN-7821',
        policyNumber: 'POL-SYN-2201',
        holder: 'Bilal Ahmed',
        product: 'DriveGuard Comprehensive',
        category: InsuranceCategory.vehicle,
        description: 'Rear bumper and boot damaged in a low-speed collision.',
        submittedDaysAgo: 3,
        amount: 385000,
        coverage: 2800000,
        files: <String, EvidenceClassification?>{
          'rear_damage.jpg': EvidenceClassification.authentic,
          'repair_estimate.jpg': EvidenceClassification.authentic,
        },
        riskScore: 18,
      ),
      claim(
        id: 'CLM-SYN-7824',
        policyNumber: 'POL-SYN-2206',
        holder: 'Omar Farooq',
        product: 'DriveGuard Comprehensive',
        category: InsuranceCategory.vehicle,
        description: 'Front of the car reported as destroyed after a crash.',
        submittedDaysAgo: 2,
        amount: 1450000,
        coverage: 2800000,
        files: <String, EvidenceClassification?>{
          'front_damage.jpg': EvidenceClassification.manipulated,
          'crash_scene.jpg': EvidenceClassification.aiGenerated,
        },
        riskScore: 87,
        confidence: 93,
        issues: <String>[
          'Inconsistent lighting around the damaged area',
          'Image metadata is missing',
        ],
      ),
      claim(
        id: 'CLM-SYN-7826',
        policyNumber: 'POL-SYN-2205',
        holder: 'Hina Malik',
        product: 'Secure Health Plus',
        category: InsuranceCategory.health,
        description: 'Emergency room visit and two days of hospitalization.',
        submittedDaysAgo: 0,
        amount: 64000,
        coverage: 1500000,
        files: <String, EvidenceClassification?>{'hospital_bill.jpg': null},
      ),
      claim(
        id: 'CLM-SYN-7819',
        policyNumber: 'POL-SYN-2202',
        holder: 'Mariam Ali',
        product: 'Secure Health Plus',
        category: InsuranceCategory.health,
        description: 'Planned surgery with a three-day hospital stay.',
        submittedDaysAgo: 6,
        amount: 127500,
        coverage: 1500000,
        files: <String, EvidenceClassification?>{
          'discharge_summary.jpg': EvidenceClassification.inconclusive,
        },
        riskScore: 46,
        confidence: 58,
        issues: <String>['The document is too blurred to analyse'],
      ),
      claim(
        id: 'CLM-SYN-7815',
        policyNumber: 'POL-SYN-2203',
        holder: 'Usman Tariq',
        product: 'HomeSafe Property Cover',
        category: InsuranceCategory.property,
        description: 'Kitchen damaged by an electrical fire.',
        submittedDaysAgo: 12,
        amount: 910000,
        coverage: 8000000,
        files: <String, EvidenceClassification?>{
          'kitchen_fire.jpg': EvidenceClassification.authentic,
        },
        riskScore: 12,
      ),
      claim(
        id: 'CLM-SYN-7802',
        policyNumber: 'POL-SYN-2207',
        holder: 'Bilal Ahmed',
        product: 'Secure Health Plus',
        category: InsuranceCategory.health,
        description: 'Reimbursement requested for an outpatient procedure.',
        submittedDaysAgo: 48,
        amount: 210000,
        coverage: 1500000,
        files: <String, EvidenceClassification?>{
          'invoice.jpg': EvidenceClassification.aiGenerated,
        },
        riskScore: 91,
        issues: <String>['The invoice appears to be computer generated'],
      ),
      claim(
        id: 'CLM-SYN-7790',
        policyNumber: 'POL-SYN-2203',
        holder: 'Usman Tariq',
        product: 'HomeSafe Property Cover',
        category: InsuranceCategory.property,
        description: 'Window and electronics lost in a burglary.',
        submittedDaysAgo: 95,
        amount: 240000,
        coverage: 8000000,
        files: <String, EvidenceClassification?>{
          'broken_window.jpg': EvidenceClassification.authentic,
        },
        riskScore: 22,
        settledDaysAgo: 86,
      ),
    ];
  }
}
