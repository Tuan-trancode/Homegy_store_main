import 'package:flutter_test_api/features/orders/models/order_model.dart';

abstract interface class OrderRepository {
  Future<List<OrderModel>> fetchOrders();
}
