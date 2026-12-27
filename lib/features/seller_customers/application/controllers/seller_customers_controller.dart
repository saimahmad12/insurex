import '../../../seller_shared/application/controllers/seller_list_controller.dart';
import '../../domain/entities/seller_customer.dart';
import '../../domain/repositories/seller_customers_reader.dart';

enum SellerCustomerFilter { all, active, inactive }

class SellerCustomersController
    extends SellerListController<SellerCustomer, SellerCustomerFilter> {
  SellerCustomersController({required SellerCustomersReader repository})
    : _repository = repository,
      super(initialFilter: SellerCustomerFilter.all);

  final SellerCustomersReader _repository;

  @override
  String get failureMessage => 'Unable to load customers. Please try again.';

  @override
  Future<List<SellerCustomer>> fetchItems() => _repository.getCustomers();

  @override
  bool matchesFilter(SellerCustomer item, SellerCustomerFilter filter) {
    return switch (filter) {
      SellerCustomerFilter.all => true,
      SellerCustomerFilter.active => item.hasActivePolicy,
      SellerCustomerFilter.inactive => !item.hasActivePolicy,
    };
  }

  @override
  String searchableText(SellerCustomer item) => <String>[
    item.fullName,
    item.email,
    item.phone,
    item.city,
    for (final SellerCustomerPolicy policy in item.policies)
      policy.policyNumber,
  ].join(' ');

  @override
  int compareItems(SellerCustomer first, SellerCustomer second) =>
      first.fullName.toLowerCase().compareTo(second.fullName.toLowerCase());
}
