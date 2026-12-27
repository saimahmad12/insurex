import 'package:flutter/foundation.dart';

enum SellerListStatus { initial, loading, loaded, failure }

/// Shared loading, searching and filtering behaviour for seller lists.
///
/// Features extend this class and only describe what is specific to their
/// records; the request lifecycle never needs to be modified.
abstract class SellerListController<T, F extends Enum> extends ChangeNotifier {
  SellerListController({required F initialFilter})
    : _selectedFilter = initialFilter;

  F _selectedFilter;
  SellerListStatus _status = SellerListStatus.initial;
  List<T> _items = <T>[];
  String _query = '';
  String? _errorMessage;
  bool _requestInProgress = false;
  bool _reloadRequested = false;
  bool _isDisposed = false;

  SellerListStatus get status => _status;
  F get selectedFilter => _selectedFilter;
  String get query => _query;
  String? get errorMessage => _errorMessage;
  bool get isRefreshing =>
      _requestInProgress && _status == SellerListStatus.loaded;
  List<T> get items => List<T>.unmodifiable(_items);

  List<T> get visibleItems {
    final String normalizedQuery = _query.trim().toLowerCase();
    return List<T>.unmodifiable(
      _items.where(
        (T item) =>
            matchesFilter(item, _selectedFilter) &&
            (normalizedQuery.isEmpty ||
                searchableText(item).toLowerCase().contains(normalizedQuery)),
      ),
    );
  }

  int countFor(F filter) =>
      _items.where((T item) => matchesFilter(item, filter)).length;

  @protected
  String get failureMessage;

  @protected
  Future<List<T>> fetchItems();

  @protected
  bool matchesFilter(T item, F filter);

  @protected
  String searchableText(T item);

  @protected
  int compareItems(T first, T second);

  /// Loads the list, keeping any existing items visible while refreshing.
  ///
  /// A call made during an active request triggers one more fetch once that
  /// request completes, so changes made in the meantime are never missed.
  Future<void> load() async {
    if (_requestInProgress) {
      _reloadRequested = true;
      return;
    }

    _requestInProgress = true;
    _errorMessage = null;
    if (_status != SellerListStatus.loaded) {
      _status = SellerListStatus.loading;
    }
    notifyListenersSafely();

    do {
      _reloadRequested = false;
      try {
        final List<T> loaded = await fetchItems();
        _items = loaded.toList()..sort(compareItems);
        _status = SellerListStatus.loaded;
        _errorMessage = null;
      } catch (_) {
        if (_status != SellerListStatus.loaded) {
          _status = SellerListStatus.failure;
        }
        _errorMessage = failureMessage;
      }
    } while (_reloadRequested && !_isDisposed);

    _requestInProgress = false;
    notifyListenersSafely();
  }

  void updateQuery(String value) {
    if (_query == value) {
      return;
    }
    _query = value;
    notifyListenersSafely();
  }

  void changeFilter(F filter) {
    if (_selectedFilter == filter) {
      return;
    }
    _selectedFilter = filter;
    notifyListenersSafely();
  }

  @protected
  void notifyListenersSafely() {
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
