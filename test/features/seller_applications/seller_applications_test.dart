import 'package:flutter_test/flutter_test.dart';
import 'package:insurancex/features/seller_applications/application/controllers/seller_application_review_controller.dart';
import 'package:insurancex/features/seller_applications/application/controllers/seller_applications_controller.dart';
import 'package:insurancex/features/seller_applications/data/repositories/mock_seller_applications_repository.dart';
import 'package:insurancex/features/seller_applications/domain/entities/seller_application.dart';

void main() {
  late MockSellerApplicationsRepository repository;
  late List<String> issued;

  setUp(() {
    issued = <String>[];
    repository = MockSellerApplicationsRepository(
      delay: Duration.zero,
      onApproved: (SellerApplication item) async => issued.add(item.id),
    );
  });

  Future<SellerApplicationReviewController> review(String id) async {
    final SellerApplicationReviewController controller =
        SellerApplicationReviewController(
          repository: repository,
          applicationId: id,
        );
    await controller.load();
    return controller;
  }

  test('starts with applications awaiting review, newest first', () async {
    final SellerApplicationsController controller =
        SellerApplicationsController(repository: repository);
    await controller.load();
    expect(
      controller.visibleItems.map((SellerApplication item) => item.id),
      <String>['APP-SYN-1048', 'APP-SYN-1045'],
    );
    controller
      ..changeFilter(SellerApplicationFilter.all)
      ..updateQuery('driveguard');
    expect(controller.visibleItems, hasLength(2));
  });

  test('approves once and issues one policy', () async {
    final SellerApplicationReviewController controller = await review(
      'APP-SYN-1048',
    );
    expect(await controller.approve(), isTrue);
    expect(controller.record?.status, SellerApplicationReviewStatus.approved);
    expect(await controller.approve(), isFalse);
    expect(await controller.reject('Changed my mind now'), isFalse);
    expect(issued, <String>['APP-SYN-1048']);
  });

  test('cannot approve while checks are pending', () async {
    final SellerApplicationReviewController controller = await review(
      'APP-SYN-1045',
    );
    expect(controller.record?.approvalBlockers, hasLength(2));
    expect(await controller.approve(), isFalse);
    await expectLater(repository.approve('APP-SYN-1045'), throwsStateError);
    expect(issued, isEmpty);
  });

  test('rejection needs a reason and stores it', () async {
    final SellerApplicationReviewController controller = await review(
      'APP-SYN-1048',
    );
    expect(await controller.reject(' '), isFalse);
    expect(await controller.reject('  Income could not be verified '), isTrue);
    expect(controller.record?.decisionReason, 'Income could not be verified');
    expect(controller.record?.isOpen, isFalse);
  });

  test('documents can be requested only while awaiting review', () async {
    final SellerApplicationReviewController controller = await review(
      'APP-SYN-1048',
    );
    expect(
      await controller.requestDocuments('Upload a recent utility bill'),
      isTrue,
    );
    expect(controller.record?.canRequestDocuments, isFalse);
    expect(
      await controller.requestDocuments('Upload a recent utility bill'),
      isFalse,
    );
  });

  test('a failed decision keeps the application open', () async {
    final SellerApplicationReviewController controller = await review(
      'APP-SYN-1048',
    );
    repository.shouldFail = true;
    expect(await controller.approve(), isFalse);
    expect(controller.actionErrorMessage, isNotNull);
    expect(controller.record?.isOpen, isTrue);
  });
}
