import 'package:flutter/foundation.dart';

import '../../../auth/domain/entities/seller_registration.dart';
import '../../domain/entities/seller_product.dart';
import '../../domain/repositories/seller_products_repository.dart';
import '../validators/seller_product_validator.dart';

class SellerProductFormController extends ChangeNotifier {
  SellerProductFormController({
    required SellerProductsRepository repository,
    required SellerProductValidator validator,
    this.originalProduct,
  }) : _repository = repository,
       _validator = validator,
       _category = originalProduct?.category;

  final SellerProductsRepository _repository;
  final SellerProductValidator _validator;
  final SellerProduct? originalProduct;

  InsuranceCategory? _category;
  Map<SellerProductField, String> _errors =
      const <SellerProductField, String>{};
  String? _errorMessage;
  bool _isSaving = false;
  bool _isDisposed = false;

  bool get isEditing => originalProduct != null;
  InsuranceCategory? get category => _category;
  String? get errorMessage => _errorMessage;
  bool get isSaving => _isSaving;

  String? errorFor(SellerProductField field) => _errors[field];

  void selectCategory(InsuranceCategory? category) {
    _category = category;
    clearError(SellerProductField.category);
    _notifyListenersSafely();
  }

  void clearError(SellerProductField field) {
    if (!_errors.containsKey(field)) {
      return;
    }
    _errors = <SellerProductField, String>{..._errors}..remove(field);
    _notifyListenersSafely();
  }

  /// Returns the saved product, or null when it was not saved.
  Future<SellerProduct?> save(SellerProductFormInput input) async {
    if (_isSaving) {
      return null;
    }
    final InsuranceCategory? selectedCategory = _category;
    _errorMessage = null;
    _errors = _validator.validate(input, hasCategory: selectedCategory != null);
    if (_errors.isNotEmpty || selectedCategory == null) {
      _errorMessage = 'Please correct the highlighted fields.';
      _notifyListenersSafely();
      return null;
    }

    _isSaving = true;
    _notifyListenersSafely();
    SellerProduct? saved;
    try {
      final SellerProductDraft draft = _createDraft(input, selectedCategory);
      final SellerProduct? original = originalProduct;
      saved = original == null
          ? await _repository.createProduct(draft)
          : await _repository.updateProduct(original.id, draft);
    } catch (_) {
      _errorMessage = 'Unable to save the product. Please try again.';
    }
    _isSaving = false;
    _notifyListenersSafely();
    return saved;
  }

  static SellerProductDraft _createDraft(
    SellerProductFormInput input,
    InsuranceCategory category,
  ) {
    return SellerProductDraft(
      name: input.name.trim(),
      category: category,
      description: input.description.trim(),
      annualPremium: SellerProductValidator.parseAmount(input.annualPremium)!,
      coverageAmount: SellerProductValidator.parseAmount(input.coverageAmount)!,
      durationMonths: int.parse(input.durationMonths.trim()),
      coveredEvents: SellerProductValidator.parseLines(input.coveredEvents),
      exclusions: SellerProductValidator.parseLines(input.exclusions),
      terms: input.terms.trim(),
    );
  }

  void _notifyListenersSafely() {
    if (!_isDisposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
