import 'package:flutter_test_api/features/dashboard/models/inventory_item_model.dart';

/// Số liệu tổng quan của đại lý hiển thị ở Dashboard.
class DashboardSummaryModel {
  final int totalSales;
  final int totalPurchased;
  final List<InventoryItemModel> inventory;
  final String dealerTier;
  final double dealerDiscountRate;

  const DashboardSummaryModel({
    required this.totalSales,
    required this.totalPurchased,
    required this.inventory,
    required this.dealerTier,
    required this.dealerDiscountRate,
  });

  int get inventoryCount => inventory.fold(0, (sum, i) => sum + i.quantity);

  int get productLineCount => inventory.length;

  factory DashboardSummaryModel.fromJson(Map<String, dynamic> json) {
    final rawInventory = json['inventory'] as List<dynamic>? ?? const [];
    return DashboardSummaryModel(
      totalSales: (json['totalSales'] as num?)?.toInt() ?? 0,
      totalPurchased: (json['totalPurchased'] as num?)?.toInt() ?? 0,
      inventory: rawInventory
          .whereType<Map<String, dynamic>>()
          .map(InventoryItemModel.fromJson)
          .toList(),
      dealerTier: json['dealerTier'] as String? ?? '',
      dealerDiscountRate: (json['dealerDiscountRate'] as num?)?.toDouble() ?? 0,
    );
  }
}
