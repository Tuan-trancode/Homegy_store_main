import 'package:flutter_test_api/features/orders/models/order_status.dart';

class OrderModel {
  final String code;
  final DateTime createdAt;
  final int itemCount;
  final String itemSummary;
  final int totalAmount;
  final OrderStatus status;

  const OrderModel({
    required this.code,
    required this.createdAt,
    required this.itemCount,
    required this.itemSummary,
    required this.totalAmount,
    required this.status,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    return OrderModel(
      code: json['code'] as String? ?? '',
      createdAt:
          DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
      itemCount: (json['itemCount'] as num?)?.toInt() ?? 0,
      itemSummary: json['itemSummary'] as String? ?? '',
      totalAmount: (json['totalAmount'] as num?)?.toInt() ?? 0,
      status: OrderStatus.fromValue(json['status'] as String?),
    );
  }
}
