import 'package:flutter/foundation.dart';

/// Base ViewModel cung cấp trạng thái loading và thông báo lỗi/thành công dùng chung.
class BaseViewModel extends ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  String? _successMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;

  @protected
  void resetMessages() {
    _errorMessage = null;
    _successMessage = null;
  }

  @protected
  void setLoading(bool loading) {
    _isLoading = loading;
    if (loading) {
      resetMessages();
    }
    notifyListeners();
  }

  @protected
  void setError(Object error) {
    _errorMessage = error.toString().replaceFirst('Exception: ', '');
    _successMessage = null;
    notifyListeners();
  }

  @protected
  void setSuccess(String message) {
    _errorMessage = null;
    _successMessage = message;
    notifyListeners();
  }

  void clearMessages() {
    if (_errorMessage == null && _successMessage == null) return;
    resetMessages();
    notifyListeners();
  }
}
