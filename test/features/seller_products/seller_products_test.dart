import 'package:flutter_test/flutter_test.dart';
import 'package:insurancex/features/auth/domain/entities/seller_registration.dart';
import 'package:insurancex/features/seller_products/application/controllers/seller_product_details_controller.dart';
import 'package:insurancex/features/seller_products/application/controllers/seller_product_form_controller.dart';
import 'package:insurancex/features/seller_products/application/controllers/seller_products_controller.dart';
import 'package:insurancex/features/seller_products/application/validators/seller_product_validator.dart';
import 'package:insurancex/features/seller_products/data/repositories/mock_seller_products_repository.dart';
import 'package:insurancex/features/seller_products/domain/entities/seller_product.dart';

const SellerProductFormInput _validInput = SellerProductFormInput(
  name: ' Crop Protect ',
  description: 'Protection for seasonal crops.',
  annualPremium: '20,000',
  coverageAmount: '500000',
  durationMonths: '6',
  coveredEvents: 'Drought\n\n Flood ',
  exclusions: '',
  terms: 'Report crop damage within seven days.',
);

void main() {
  late MockSellerProductsRepository repository;

  setUp(() {
    repository = MockSellerProductsRepository(delay: Duration.zero);
  });

  SellerProductFormController formController({SellerProduct? original}) =>
      SellerProductFormController(
        repository: repository,
        validator: const SellerProductValidator(),
        originalProduct: original,
      );

  test('filters products by status and searches by category', () async {
    final SellerProductsController controller = SellerProductsController(
      repository: repository,
    );
    await controller.load();
    controller.changeFilter(SellerProductFilter.inactive);
    expect(controller.visibleItems.single.name, 'Travel Easy International');
    controller
      ..changeFilter(SellerProductFilter.all)
      ..updateQuery('vehicle');
    expect(controller.visibleItems.single.name, 'DriveGuard Comprehensive');
  });

  test('validator reports every invalid field', () {
    const SellerProductFormInput invalid = SellerProductFormInput(
      name: 'A',
      description: '',
      annualPremium: '-5',
      coverageAmount: 'abc',
      durationMonths: '0',
      coveredEvents: ' \n ',
      exclusions: '',
      terms: '',
    );
    expect(
      const SellerProductValidator()
          .validate(invalid, hasCategory: false)
          .keys
          .toSet(),
      SellerProductField.values.toSet(),
    );
  });

  test('creates a product from normalized input', () async {
    final SellerProductFormController controller = formController()
      ..selectCategory(InsuranceCategory.agriculture);
    final SellerProduct? product = await controller.save(_validInput);

    expect(product?.name, 'Crop Protect');
    expect(product?.annualPremium, 20000);
    expect(product?.coveredEvents, <String>['Drought', 'Flood']);
    expect((await repository.getProducts()).first.id, product?.id);
  });

  test('does not save without a category', () async {
    final SellerProductFormController controller = formController();
    expect(await controller.save(_validInput), isNull);
    expect(controller.errorFor(SellerProductField.category), isNotNull);
    expect(await repository.getProducts(), hasLength(5));
  });

  test('editing keeps identity, status and policy count', () async {
    final SellerProduct original = (await repository.getProductById(
      'PRD-SYN-101',
    ))!;
    final SellerProduct? updated = await formController(
      original: original,
    ).save(_validInput);

    expect(updated?.id, original.id);
    expect(updated?.name, 'Crop Protect');
    expect(updated?.status, original.status);
    expect(updated?.activePolicyCount, original.activePolicyCount);
    expect(await repository.getProducts(), hasLength(5));
  });

  test('reports a save failure', () async {
    repository.shouldFail = true;
    final SellerProductFormController controller = formController()
      ..selectCategory(InsuranceCategory.life);
    expect(await controller.save(_validInput), isNull);
    expect(controller.errorMessage, contains('Unable to save'));
    expect(controller.isSaving, isFalse);
  });

  test('toggles status and refuses to delete products in use', () async {
    final SellerProductDetailsController controller =
        SellerProductDetailsController(
          repository: repository,
          productId: 'PRD-SYN-101',
        );
    await controller.load();
    expect(await controller.toggleStatus(), isTrue);
    expect(controller.record?.isActive, isFalse);
    expect(await controller.delete(), isFalse);
    await expectLater(
      repository.deleteProduct('PRD-SYN-101'),
      throwsStateError,
    );
  });

  test('deletes unused products', () async {
    final SellerProductDetailsController controller =
        SellerProductDetailsController(
          repository: repository,
          productId: 'PRD-SYN-105',
        );
    await controller.load();
    expect(await controller.delete(), isTrue);
    expect(await repository.getProductById('PRD-SYN-105'), isNull);
  });
}
