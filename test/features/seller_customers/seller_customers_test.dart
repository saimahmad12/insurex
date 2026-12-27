import 'package:flutter_test/flutter_test.dart';
import 'package:insurancex/features/seller_applications/data/repositories/mock_seller_applications_repository.dart';
import 'package:insurancex/features/seller_applications/domain/entities/seller_application.dart';
import 'package:insurancex/features/seller_customers/application/controllers/seller_customer_details_controller.dart';
import 'package:insurancex/features/seller_customers/application/controllers/seller_customers_controller.dart';
import 'package:insurancex/features/seller_customers/data/repositories/mock_seller_customers_repository.dart';
import 'package:insurancex/features/seller_customers/domain/entities/seller_customer.dart';
import 'package:insurancex/features/seller_shared/application/controllers/seller_record_controller.dart';

void main() {
  late MockSellerCustomersRepository repository;

  setUp(() {
    repository = MockSellerCustomersRepository(delay: Duration.zero);
  });

  Future<SellerApplication> application(String id) async =>
      (await MockSellerApplicationsRepository(
        delay: Duration.zero,
      ).getApplicationById(id))!;

  test('lists by name, filters expired and finds by policy number', () async {
    final SellerCustomersController controller = SellerCustomersController(
      repository: repository,
    );
    await controller.load();
    expect(controller.visibleItems.first.fullName, 'Bilal Ahmed');
    controller.changeFilter(SellerCustomerFilter.inactive);
    expect(controller.visibleItems.single.fullName, 'Tariq Mehmood');
    controller
      ..changeFilter(SellerCustomerFilter.all)
      ..updateQuery('pol-syn-2203');
    expect(controller.visibleItems.single.fullName, 'Usman Tariq');
  });

  test('premium only counts active policies', () async {
    final List<SellerCustomer> customers = await repository.getCustomers();
    SellerCustomer named(String name) => customers.firstWhere(
      (SellerCustomer customer) => customer.fullName == name,
    );
    expect(named('Bilal Ahmed').activePremium, 110000);
    expect(named('Tariq Mehmood').activePremium, 0);
  });

  test('issuing a policy adds a new customer', () async {
    repository.issuePolicyFor(await application('APP-SYN-1048'));
    final List<SellerCustomer> customers = await repository.getCustomers();
    expect(customers, hasLength(8));
    expect(customers.last.fullName, 'Ayesha Rahman');
    expect(customers.last.hasActivePolicy, isTrue);
  });

  test('issuing a policy extends an existing customer', () async {
    repository.issuePolicyFor(await application('APP-SYN-1046'));
    final List<SellerCustomer> customers = await repository.getCustomers();
    expect(customers, hasLength(7));
    final SellerCustomer sara = customers.firstWhere(
      (SellerCustomer customer) => customer.fullName == 'Sara Khan',
    );
    expect(sara.policies, hasLength(2));
    expect(sara.id, 'CUS-SYN-304');
  });

  test('reports an unknown customer', () async {
    final SellerCustomerDetailsController controller =
        SellerCustomerDetailsController(
          repository: repository,
          customerId: 'missing',
        );
    await controller.load();
    expect(controller.status, SellerRecordStatus.notFound);
  });
}
