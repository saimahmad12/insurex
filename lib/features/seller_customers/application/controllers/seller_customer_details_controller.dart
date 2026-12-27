import '../../../seller_shared/application/controllers/seller_record_controller.dart';
import '../../domain/entities/seller_customer.dart';
import '../../domain/repositories/seller_customers_reader.dart';

class SellerCustomerDetailsController
    extends SellerRecordController<SellerCustomer> {
  SellerCustomerDetailsController({
    required SellerCustomersReader repository,
    required this.customerId,
  }) : _repository = repository;

  final SellerCustomersReader _repository;
  final String customerId;

  @override
  String get failureMessage =>
      'Unable to load this customer. Please try again.';

  @override
  Future<SellerCustomer?> fetchRecord() =>
      _repository.getCustomerById(customerId);
}
