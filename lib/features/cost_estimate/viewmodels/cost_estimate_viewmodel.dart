import 'package:flutter_test_api/core/viewmodel/base_viewmodel.dart';
import 'package:flutter_test_api/features/cost_estimate/models/estimate_product_model.dart';
import 'package:flutter_test_api/features/cost_estimate/repositories/cost_estimate_repository.dart';

class CostEstimateViewModel extends BaseViewModel {
  CostEstimateViewModel({required this._repository});

  final CostEstimateRepository _repository;

  List<EstimateProductModel> _products = const [];
  double _discountRate = 0;
  bool _isSubmitting = false;

  List<EstimateProductModel> get products => _products;
  double get discountRate => _discountRate;
  bool get isSubmitting => _isSubmitting;
  bool get isEmpty => _products.isEmpty;

  int get totalQuantity => _products.fold(0, (sum, p) => sum + p.quantity);
  int get subtotal => _products.fold(0, (sum, p) => sum + p.lineTotal);
  int get discountAmount => (subtotal * _discountRate).round();
  int get totalAmount => subtotal - discountAmount;
  bool get canSubmit => totalQuantity > 0 && !_isSubmitting;

  Future<void> loadEstimate() async {
    setLoading(true);
    try {
      final (catalog, rate) = await (
        _repository.fetchDealerCatalog(),
        _repository.fetchDealerDiscountRate(),
      ).wait;
      _products = catalog;
      _discountRate = rate;
    } catch (error) {
      setError(error);
    } finally {
      setLoading(false);
    }
  }

  void increase(String productId) => _changeQuantity(productId, 1);

  void decrease(String productId) => _changeQuantity(productId, -1);

  /// Trả về mã đơn nếu thành công, `null` nếu thất bại.
  Future<String?> submit() async {
    if (!canSubmit) return null;

    _isSubmitting = true;
    notifyListeners();
    try {
      final selected = _products.where((p) => p.quantity > 0).toList();
      return await _repository.submitEstimate(selected);
    } catch (error) {
      setError(error);
      return null;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  void _changeQuantity(String productId, int delta) {
    final index = _products.indexWhere((p) => p.id == productId);
    if (index == -1) return;

    final next = _products[index].quantity + delta;
    if (next < 0) return;

    _products = [..._products]
      ..[index] = _products[index].copyWith(quantity: next);
    notifyListeners();
  }
}
