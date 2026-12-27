import '../entities/seller_product.dart';

/// Read access, for features that only need to look at products.
abstract interface class SellerProductsReader {
  Future<List<SellerProduct>> getProducts();

  Future<SellerProduct?> getProductById(String productId);
}

abstract interface class SellerProductsRepository
    implements SellerProductsReader {
  Future<SellerProduct> createProduct(SellerProductDraft draft);

  Future<SellerProduct> updateProduct(
    String productId,
    SellerProductDraft draft,
  );

  Future<SellerProduct> changeStatus(
    String productId,
    SellerProductStatus status,
  );

  Future<void> deleteProduct(String productId);
}
