import '../../../seller_shared/application/controllers/seller_record_controller.dart';
import '../../domain/entities/seller_product.dart';
import '../../domain/repositories/seller_products_repository.dart';

class SellerProductDetailsController
    extends SellerRecordController<SellerProduct> {
  SellerProductDetailsController({
    required SellerProductsRepository repository,
    required this.productId,
  }) : _repository = repository;

  final SellerProductsRepository _repository;
  final String productId;

  @override
  String get failureMessage => 'Unable to load this product. Please try again.';

  @override
  Future<SellerProduct?> fetchRecord() => _repository.getProductById(productId);

  Future<bool> toggleStatus() async {
    final SellerProduct? product = record;
    if (product == null) {
      return false;
    }
    return submit(
      () => _repository.changeStatus(
        product.id,
        product.isActive
            ? SellerProductStatus.inactive
            : SellerProductStatus.active,
      ),
      failureMessage: 'Unable to change the product status. Please try again.',
    );
  }

  Future<bool> delete() async {
    final SellerProduct? product = record;
    if (product == null || !product.canBeDeleted) {
      return false;
    }
    return submitAction(
      () => _repository.deleteProduct(product.id),
      failureMessage: 'Unable to delete this product. Please try again.',
    );
  }
}
