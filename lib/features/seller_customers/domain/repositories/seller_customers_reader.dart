import '../entities/seller_customer.dart';

/// Insurance companies can view their policyholders but never edit them.
abstract interface class SellerCustomersReader {
  Future<List<SellerCustomer>> getCustomers();

  Future<SellerCustomer?> getCustomerById(String customerId);
}
