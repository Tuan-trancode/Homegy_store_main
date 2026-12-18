import 'package:flutter_test_api/features/orders/models/order_model.dart';
import 'package:flutter_test_api/features/orders/models/order_status.dart';
import 'package:flutter_test_api/features/orders/repositories/order_repository.dart';

/// Dữ liệu giả lập — dùng tạm khi chưa có API.
class MockOrderRepository implements OrderRepository {
  MockOrderRepository({this.latency = const Duration(milliseconds: 300)});

  final Duration latency;

  @override
  Future<List<OrderModel>> fetchOrders() async {
    await Future<void>.delayed(latency);
    return [
      OrderModel(
        code: '#DH-2026-018',
        createdAt: DateTime(2026, 12, 11),
        itemCount: 12,
        itemSummary: 'Công tắc 3 nút, Hub Zigbee',
        totalAmount: 8450000,
        status: OrderStatus.shipping,
      ),
      OrderModel(
        code: '#DH-2026-017',
        createdAt: DateTime(2026, 12, 9),
        itemCount: 6,
        itemSummary: 'Cảm biến cửa, Ổ cắm Wi-Fi',
        totalAmount: 3120000,
        status: OrderStatus.pending,
      ),
      OrderModel(
        code: '#DH-2026-012',
        createdAt: DateTime(2026, 11, 28),
        itemCount: 20,
        itemSummary: 'Combo nhà thông minh 3PN',
        totalAmount: 18900000,
        status: OrderStatus.completed,
      ),
      OrderModel(
        code: '#DH-2026-005',
        createdAt: DateTime(2026, 11, 15),
        itemCount: 4,
        itemSummary: 'Công tắc rèm thông minh',
        totalAmount: 2200000,
        status: OrderStatus.completed,
      ),
    ];
  }
}
