import 'package:flutter_test_api/features/dashboard/models/dashboard_summary_model.dart';
import 'package:flutter_test_api/features/dashboard/models/inventory_item_model.dart';
import 'package:flutter_test_api/features/dashboard/repositories/dashboard_repository.dart';

/// Dữ liệu giả lập — dùng tạm khi chưa có API.
class MockDashboardRepository implements DashboardRepository {
  MockDashboardRepository({this.latency = const Duration(milliseconds: 300)});

  final Duration latency;

  @override
  Future<DashboardSummaryModel> fetchSummary() async {
    await Future<void>.delayed(latency);
    return const DashboardSummaryModel(
      totalSales: 142500000,
      totalPurchased: 98200000,
      dealerTier: 'Đại lý Vàng',
      dealerDiscountRate: 0.2,
      inventory: [
        InventoryItemModel(productName: 'Công tắc cảm ứng 3 nút', quantity: 16),
        InventoryItemModel(productName: 'Bộ điều khiển trung tâm', quantity: 5),
        InventoryItemModel(
          productName: 'Cảm biến cửa thông minh',
          quantity: 11,
        ),
        InventoryItemModel(productName: 'Ổ cắm âm tường Wi-Fi', quantity: 6),
      ],
    );
  }
}
