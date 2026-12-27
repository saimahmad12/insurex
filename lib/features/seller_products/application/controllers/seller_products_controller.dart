import '../../../seller_shared/application/controllers/seller_list_controller.dart';
import '../../domain/entities/seller_product.dart';
import '../../domain/repositories/seller_products_repository.dart';

enum SellerProductFilter { all, active, inactive }

class SellerProductsController
    extends SellerListController<SellerProduct, SellerProductFilter> {
  SellerProductsController({required SellerProductsReader repository})
    : _repository = repository,
      super(initialFilter: SellerProductFilter.all);

  final SellerProductsReader _repository;

  @override
  String get failureMessage =>
      'Unable to load your products. Please try again.';

  @override
  Future<List<SellerProduct>> fetchItems() => _repository.getProducts();

  @override
  bool matchesFilter(SellerProduct item, SellerProductFilter filter) {
    return switch (filter) {
      SellerProductFilter.all => true,
      SellerProductFilter.active => item.isActive,
      SellerProductFilter.inactive => !item.isActive,
    };
  }

  @override
  String searchableText(SellerProduct item) =>
      '${item.name} ${item.category.name} ${item.id}';

  @override
  int compareItems(SellerProduct first, SellerProduct second) =>
      second.updatedAt.compareTo(first.updatedAt);
}
