import 'package:flutter_test/flutter_test.dart';
import 'package:insurancex/features/claims/domain/entities/blockchain_claim_record.dart';
import 'package:insurancex/features/claims/domain/entities/fraud_risk_level.dart';
import 'package:insurancex/features/seller_claims/application/controllers/seller_claim_review_controller.dart';
import 'package:insurancex/features/seller_claims/application/controllers/seller_claims_controller.dart';
import 'package:insurancex/features/seller_claims/data/repositories/mock_seller_claims_repository.dart';
import 'package:insurancex/features/seller_claims/domain/entities/seller_claim.dart';

const String _reason = 'Evidence matches the report';

void main() {
  late MockSellerClaimsRepository repository;

  setUp(() {
    repository = MockSellerClaimsRepository(delay: Duration.zero);
  });

  Future<SellerClaimReviewController> review(String id) async {
    final SellerClaimReviewController controller = SellerClaimReviewController(
      repository: repository,
      claimId: id,
    );
    await controller.load();
    return controller;
  }

  test('open claims are ordered by risk with unknown scores early', () async {
    final SellerClaimsController controller = SellerClaimsController(
      repository: repository,
    );
    await controller.load();
    expect(
      controller.visibleItems.map((SellerClaim claim) => claim.riskLevel),
      <FraudRiskLevel>[
        FraudRiskLevel.high,
        FraudRiskLevel.pending,
        FraudRiskLevel.medium,
        FraudRiskLevel.low,
      ],
    );
    controller.changeFilter(SellerClaimFilter.highRisk);
    expect(controller.visibleItems.single.id, 'CLM-SYN-7824');
  });

  test('approval is limited to the payable amount', () async {
    final SellerClaimReviewController controller = await review('CLM-SYN-7821');
    for (final double amount in <double>[0, -1, 385001, double.nan]) {
      expect(
        await controller.approve(amount: amount, reason: _reason),
        isFalse,
      );
    }
    expect(await controller.approve(amount: 300000, reason: 'ok'), isFalse);
    expect(await controller.approve(amount: 300000, reason: _reason), isTrue);
    expect(controller.record?.decision?.approvedAmount, 300000);
    expect(
      controller.record?.blockchainRecord.status,
      BlockchainRecordStatus.verificationPending,
    );
  });

  test('payable amount never exceeds coverage', () async {
    final SellerClaim claim = (await repository.getClaimById('CLM-SYN-7821'))!;
    final SellerClaim overCoverage = SellerClaim(
      id: claim.id,
      policyNumber: claim.policyNumber,
      policyHolderName: claim.policyHolderName,
      productName: claim.productName,
      category: claim.category,
      incidentDescription: claim.incidentDescription,
      incidentDate: claim.incidentDate,
      submittedAt: claim.submittedAt,
      claimedAmount: 900,
      coverageAmount: 500,
      status: claim.status,
      evidence: claim.evidence,
      blockchainRecord: claim.blockchainRecord,
    );
    expect(overCoverage.maximumPayable, 500);
    expect(overCoverage.isPayable(501), isFalse);
  });

  test('a claim is settled only once and only after approval', () async {
    final SellerClaimReviewController open = await review('CLM-SYN-7821');
    expect(await open.settle(), isFalse);
    await expectLater(repository.settle('CLM-SYN-7821'), throwsStateError);

    final SellerClaimReviewController approved = await review('CLM-SYN-7815');
    expect(await approved.settle(), isTrue);
    expect(approved.record?.settledAt, isNotNull);
    expect(await approved.settle(), isFalse);
  });

  test('decided claims cannot be decided again', () async {
    final SellerClaimReviewController controller = await review('CLM-SYN-7824');
    expect(await controller.reject('Images were manipulated'), isTrue);
    expect(await controller.approve(amount: 1, reason: _reason), isFalse);
    expect(await controller.requestEvidence(_reason), isFalse);
  });

  test('claims without an AI score can be reviewed manually', () async {
    final SellerClaimReviewController controller = await review('CLM-SYN-7826');
    expect(controller.record?.riskLevel, FraudRiskLevel.pending);
    expect(await controller.requestEvidence(_reason), isTrue);
    expect(controller.record?.status, SellerClaimReviewStatus.evidenceRequired);
  });

  test('a failed decision is reported and changes nothing', () async {
    final SellerClaimReviewController controller = await review('CLM-SYN-7821');
    repository.shouldFail = true;
    expect(await controller.reject('Images were manipulated'), isFalse);
    expect(controller.actionErrorMessage, isNotNull);
    expect(controller.record?.canBeDecided, isTrue);
  });
}
