import 'package:flutter_test_api/core/viewmodel/base_viewmodel.dart';
import 'package:flutter_test_api/features/orders/models/order_model.dart';
import 'package:flutter_test_api/features/orders/models/order_tab.dart';
import 'package:flutter_test_api/features/orders/repositories/order_repository.dart';

class OrderViewModel extends BaseViewModel {
  OrderViewModel({required this._repository});

  final OrderRepository _repository;

  List<OrderModel> _orders = const [];
  OrderTab _selectedTab = OrderTab.current;

  OrderTab get selectedTab => _selectedTab;

  List<OrderModel> get visibleOrders {
    final wantActive = _selectedTab == OrderTab.current;
    return _orders.where((o) => o.status.isActive == wantActive).toList();
  }

  bool get isEmpty => visibleOrders.isEmpty;

  Future<void> loadOrders() async {
    setLoading(true);
    try {
      _orders = await _repository.fetchOrders();
    } catch (error) {
      setError(error);
    } finally {
      setLoading(false);
    }
  }

  void selectTab(OrderTab tab) {
    if (_selectedTab == tab) return;
    _selectedTab = tab;
    notifyListeners();
  }
}
