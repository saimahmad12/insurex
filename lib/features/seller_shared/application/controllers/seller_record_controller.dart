import 'package:flutter/foundation.dart';

enum SellerRecordStatus { initial, loading, loaded, notFound, failure }

/// Shared loading and submission behaviour for a single seller record.
abstract class SellerRecordController<T extends Object> extends ChangeNotifier {
  SellerRecordStatus _status = SellerRecordStatus.initial;
  T? _record;
  String? _errorMessage;
  String? _actionErrorMessage;
  bool _isSubmitting = false;
  bool _isDisposed = false;

  SellerRecordStatus get status => _status;
  T? get record => _record;
  String? get errorMessage => _errorMessage;
  String? get actionErrorMessage => _actionErrorMessage;
  bool get isSubmitting => _isSubmitting;

  @protected
  String get failureMessage;

  @protected
  Future<T?> fetchRecord();

  Future<void> load() async {
    if (_status == SellerRecordStatus.loading || _isSubmitting) {
      return;
    }
    _status = SellerRecordStatus.loading;
    _errorMessage = null;
    _actionErrorMessage = null;
    _notifyListenersSafely();

    try {
      _record = await fetchRecord();
      _status = _record == null
          ? SellerRecordStatus.notFound
          : SellerRecordStatus.loaded;
    } catch (_) {
      _status = SellerRecordStatus.failure;
      _errorMessage = failureMessage;
    }
    _notifyListenersSafely();
  }

  /// Runs [action] and stores the updated record it returns.
  @protected
  Future<bool> submit(
    Future<T> Function() action, {
    required String failureMessage,
  }) {
    return submitAction(() async {
      _record = await action();
    }, failureMessage: failureMessage);
  }

  /// Runs an [action] that does not produce an updated record.
  ///
  /// Only one action can run at a time, which prevents double submission.
  @protected
  Future<bool> submitAction(
    Future<void> Function() action, {
    required String failureMessage,
  }) async {
    if (_isSubmitting) {
      return false;
    }
    _isSubmitting = true;
    _actionErrorMessage = null;
    _notifyListenersSafely();

    bool succeeded = false;
    try {
      await action();
      succeeded = true;
    } catch (_) {
      _actionErrorMessage = failureMessage;
    }
    _isSubmitting = false;
    _notifyListenersSafely();
    return succeeded;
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
