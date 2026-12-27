import '../../../auth/domain/entities/seller_registration.dart';
import '../../domain/entities/seller_product.dart';
import '../../domain/repositories/seller_products_repository.dart';

class MockSellerProductsRepository implements SellerProductsRepository {
  MockSellerProductsRepository({
    this.delay = const Duration(milliseconds: 500),
    this.shouldFail = false,
    List<SellerProduct>? initialProducts,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now {
    _products = <SellerProduct>[
      ...initialProducts ?? _defaultProducts(_clock()),
    ];
  }

  final Duration delay;
  final DateTime Function() _clock;
  late final List<SellerProduct> _products;
  bool shouldFail;
  int _createdCount = 0;

  @override
  Future<List<SellerProduct>> getProducts() async {
    await _respond();
    return List<SellerProduct>.unmodifiable(_products);
  }

  @override
  Future<SellerProduct?> getProductById(String productId) async {
    await _respond();
    final int index = _indexOf(productId);
    return index < 0 ? null : _products[index];
  }

  @override
  Future<SellerProduct> createProduct(SellerProductDraft draft) async {
    await _respond();
    _createdCount++;
    final SellerProduct product = SellerProduct(
      id: 'PRD-NEW-${_createdCount.toString().padLeft(3, '0')}',
      details: draft,
      status: SellerProductStatus.active,
      activePolicyCount: 0,
      updatedAt: _clock(),
    );
    _products.insert(0, product);
    return product;
  }

  @override
  Future<SellerProduct> updateProduct(
    String productId,
    SellerProductDraft draft,
  ) async {
    await _respond();
    return _replace(
      productId,
      (SellerProduct current) => SellerProduct(
        id: current.id,
        details: draft,
        status: current.status,
        activePolicyCount: current.activePolicyCount,
        updatedAt: _clock(),
      ),
    );
  }

  @override
  Future<SellerProduct> changeStatus(
    String productId,
    SellerProductStatus status,
  ) async {
    await _respond();
    return _replace(
      productId,
      (SellerProduct current) => SellerProduct(
        id: current.id,
        details: current.details,
        status: status,
        activePolicyCount: current.activePolicyCount,
        updatedAt: _clock(),
      ),
    );
  }

  @override
  Future<void> deleteProduct(String productId) async {
    await _respond();
    final int index = _requireIndex(productId);
    if (!_products[index].canBeDeleted) {
      throw StateError('Products with active policies cannot be deleted.');
    }
    _products.removeAt(index);
  }

  /// Simulates the backend counting a newly issued policy.
  void recordIssuedPolicy(String productId) {
    if (_indexOf(productId) < 0) {
      return;
    }
    _replace(
      productId,
      (SellerProduct current) => SellerProduct(
        id: current.id,
        details: current.details,
        status: current.status,
        activePolicyCount: current.activePolicyCount + 1,
        updatedAt: current.updatedAt,
      ),
    );
  }

  SellerProduct _replace(
    String productId,
    SellerProduct Function(SellerProduct current) update,
  ) {
    final int index = _requireIndex(productId);
    return _products[index] = update(_products[index]);
  }

  int _indexOf(String productId) =>
      _products.indexWhere((SellerProduct product) => product.id == productId);

  int _requireIndex(String productId) {
    final int index = _indexOf(productId);
    if (index < 0) {
      throw StateError('Product $productId does not exist.');
    }
    return index;
  }

  Future<void> _respond() async {
    if (delay > Duration.zero) {
      await Future<void>.delayed(delay);
    }
    if (shouldFail) {
      throw StateError('Synthetic seller products failure.');
    }
  }

  static List<SellerProduct> _defaultProducts(DateTime now) {
    SellerProduct product({
      required String id,
      required String name,
      required InsuranceCategory category,
      required String description,
      required double premium,
      required double coverage,
      required List<String> covered,
      required List<String> exclusions,
      required int policies,
      required int updatedDaysAgo,
      SellerProductStatus status = SellerProductStatus.active,
    }) {
      return SellerProduct(
        id: id,
        details: SellerProductDraft(
          name: name,
          category: category,
          description: description,
          annualPremium: premium,
          coverageAmount: coverage,
          durationMonths: 12,
          coveredEvents: covered,
          exclusions: exclusions,
          terms:
              'Cover starts after verified premium payment. Claims must be reported within 14 days of the incident.',
        ),
        status: status,
        activePolicyCount: policies,
        updatedAt: now.subtract(Duration(days: updatedDaysAgo)),
      );
    }

    return <SellerProduct>[
      product(
        id: 'PRD-SYN-101',
        name: 'Secure Health Plus',
        category: InsuranceCategory.health,
        description:
            'Hospitalization and emergency cover for individuals and families.',
        premium: 48000,
        coverage: 1500000,
        covered: <String>['Hospitalization', 'Emergency surgery', 'Ambulance'],
        exclusions: <String>['Cosmetic treatment', 'Undeclared conditions'],
        policies: 3,
        updatedDaysAgo: 6,
      ),
      product(
        id: 'PRD-SYN-102',
        name: 'DriveGuard Comprehensive',
        category: InsuranceCategory.vehicle,
        description: 'Accident, theft and third-party cover for private cars.',
        premium: 62000,
        coverage: 2800000,
        covered: <String>['Collision', 'Theft', 'Third-party damage'],
        exclusions: <String>['Unlicensed driving', 'Racing'],
        policies: 2,
        updatedDaysAgo: 12,
      ),
      product(
        id: 'PRD-SYN-103',
        name: 'Family Life Shield',
        category: InsuranceCategory.life,
        description: 'Term life protection with a lump-sum family benefit.',
        premium: 36000,
        coverage: 5000000,
        covered: <String>['Natural death', 'Accidental death'],
        exclusions: <String>['Fraudulent disclosure'],
        policies: 1,
        updatedDaysAgo: 20,
      ),
      product(
        id: 'PRD-SYN-104',
        name: 'HomeSafe Property Cover',
        category: InsuranceCategory.property,
        description: 'Fire, flood and burglary protection for owned homes.',
        premium: 55000,
        coverage: 8000000,
        covered: <String>['Fire', 'Flood', 'Burglary'],
        exclusions: <String>['Wear and tear', 'Vacant property'],
        policies: 1,
        updatedDaysAgo: 31,
      ),
      product(
        id: 'PRD-SYN-105',
        name: 'Travel Easy International',
        category: InsuranceCategory.travel,
        description: 'Medical and baggage protection for international trips.',
        premium: 14000,
        coverage: 900000,
        covered: <String>['Medical emergency', 'Lost baggage'],
        exclusions: <String>['Extreme sports'],
        policies: 0,
        updatedDaysAgo: 45,
        status: SellerProductStatus.inactive,
      ),
    ];
  }
}
