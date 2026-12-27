import 'package:flutter_test/flutter_test.dart';
import 'package:insurancex/features/auth/domain/entities/seller_registration.dart';
import 'package:insurancex/features/claims/domain/entities/ai_verification_result.dart';
import 'package:insurancex/features/claims/domain/entities/blockchain_claim_record.dart';
import 'package:insurancex/features/seller_claims/application/controllers/seller_claim_details_controller.dart';
import 'package:insurancex/features/seller_claims/application/controllers/seller_claims_controller.dart';
import 'package:insurancex/features/seller_claims/data/repositories/mock_seller_claims_repository.dart';
import 'package:insurancex/features/seller_claims/domain/entities/seller_claim.dart';
import 'package:insurancex/features/seller_claims/domain/services/seller_claim_auto_decision.dart';

SellerClaim _claim({
  int? score,
  double claimed = 900,
  double coverage = 500,
  SellerClaimReviewStatus status = SellerClaimReviewStatus.underReview,
}) {
  final DateTime date = DateTime(2026, 9, 5);
  return SellerClaim(
    id: 'CLM-1',
    policyNumber: 'POL-1',
    policyHolderName: 'Bilal Ahmed',
    productName: 'DriveGuard',
    category: InsuranceCategory.vehicle,
    incidentDescription: 'Damaged bumper.',
    incidentDate: date,
    submittedAt: date,
    claimedAmount: claimed,
    coverageAmount: coverage,
    status: status,
    evidence: const <SellerClaimEvidence>[],
    blockchainRecord: const BlockchainClaimRecord(
      status: BlockchainRecordStatus.verificationPending,
      verificationStatus: 'Waiting',
    ),
    aiResult: score == null
        ? null
        : AiVerificationResult(
            classification: EvidenceClassification.authentic,
            fraudRiskScore: score,
            confidenceScore: 90,
            detectedIssues: const <String>[],
            requiresManualReview: false,
            modelVersion: 'test',
            analysisTimestamp: date.add(const Duration(minutes: 5)),
            analysedImageCount: 1,
          ),
  );
}

void main() {
  const SellerClaimAutoDecision autoDecision = SellerClaimAutoDecision();
  late MockSellerClaimsRepository repository;

  setUp(() {
    repository = MockSellerClaimsRepository(delay: Duration.zero);
  });

  Future<SellerClaimDetailsController> details(String id) async {
    final SellerClaimDetailsController controller =
        SellerClaimDetailsController(repository: repository, claimId: id);
    await controller.load();
    return controller;
  }

  test('the risk score alone decides a claim, including the limits', () {
    const Map<int, SellerClaimReviewStatus> expected =
        <int, SellerClaimReviewStatus>{
          0: SellerClaimReviewStatus.approved,
          30: SellerClaimReviewStatus.approved,
          31: SellerClaimReviewStatus.evidenceRequired,
          60: SellerClaimReviewStatus.evidenceRequired,
          61: SellerClaimReviewStatus.rejected,
          100: SellerClaimReviewStatus.rejected,
        };
    expected.forEach((int score, SellerClaimReviewStatus status) {
      final SellerClaim decided = autoDecision.apply(_claim(score: score));
      expect(decided.status, status, reason: 'score $score');
      expect(decided.decision?.reason, contains('$score%'));
      expect(
        decided.decision?.decidedAt,
        decided.aiResult?.analysisTimestamp,
        reason: 'decided when the analysis finished',
      );
    });
  });

  test('only an approval has an amount and it never exceeds coverage', () {
    expect(autoDecision.apply(_claim(score: 10)).decision?.approvedAmount, 500);
    expect(
      autoDecision
          .apply(_claim(score: 10, claimed: 300))
          .decision
          ?.approvedAmount,
      300,
    );
    expect(
      autoDecision.apply(_claim(score: 90)).decision?.approvedAmount,
      isNull,
    );
  });

  test('a claim without a score waits and a decided claim is not changed', () {
    final SellerClaim waiting = autoDecision.apply(_claim());
    expect(waiting.status, SellerClaimReviewStatus.underReview);
    expect(waiting.decision, isNull);
    expect(
      autoDecision
          .apply(_claim(score: 90, status: SellerClaimReviewStatus.settled))
          .status,
      SellerClaimReviewStatus.settled,
    );
  });

  test('every stored claim follows the rule', () async {
    for (final SellerClaim claim in await repository.getClaims()) {
      final int? score = claim.aiResult?.fraudRiskScore;
      if (score == null) {
        expect(claim.status, SellerClaimReviewStatus.underReview);
      } else if (score <= 30) {
        expect(claim.decision?.approvedAmount, claim.maximumPayable);
      } else if (score <= 60) {
        expect(claim.status, SellerClaimReviewStatus.evidenceRequired);
      } else {
        expect(claim.status, SellerClaimReviewStatus.rejected);
      }
    }
  });

  test('claims are listed newest first and filtered by outcome', () async {
    final SellerClaimsController controller = SellerClaimsController(
      repository: repository,
    );
    await controller.load();
    expect(controller.visibleItems, hasLength(7));
    expect(controller.visibleItems.first.id, 'CLM-SYN-7826');
    expect(controller.countFor(SellerClaimFilter.toSettle), 2);
    expect(controller.countFor(SellerClaimFilter.open), 2);
    expect(controller.countFor(SellerClaimFilter.rejected), 2);
    expect(controller.countFor(SellerClaimFilter.settled), 1);
  });

  test('only an approved claim can be settled, and only once', () async {
    for (final String id in <String>[
      'CLM-SYN-7826',
      'CLM-SYN-7824',
      'CLM-SYN-7819',
    ]) {
      expect(await (await details(id)).settle(), isFalse);
      await expectLater(repository.settle(id), throwsStateError);
    }

    final SellerClaimDetailsController approved = await details('CLM-SYN-7821');
    expect(await approved.settle(), isTrue);
    expect(approved.record?.settledAt, isNotNull);
    expect(
      approved.record?.blockchainRecord.status,
      BlockchainRecordStatus.verificationPending,
    );
    expect(await approved.settle(), isFalse);
  });

  test('a failed settlement is reported and changes nothing', () async {
    final SellerClaimDetailsController controller = await details(
      'CLM-SYN-7821',
    );
    repository.shouldFail = true;
    expect(await controller.settle(), isFalse);
    expect(controller.actionErrorMessage, isNotNull);
    expect(controller.record?.canBeSettled, isTrue);
  });
}
