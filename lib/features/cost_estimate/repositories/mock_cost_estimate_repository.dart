import 'package:flutter_test_api/features/cost_estimate/models/estimate_product_model.dart';
import 'package:flutter_test_api/features/cost_estimate/repositories/cost_estimate_repository.dart';

/// Dữ liệu giả lập — dùng tạm khi chưa có API.
class MockCostEstimateRepository implements CostEstimateRepository {
  MockCostEstimateRepository({
    this.latency = const Duration(milliseconds: 300),
  });

  final Duration latency;

  @override
  Future<List<EstimateProductModel>> fetchDealerCatalog() async {
    await Future<void>.delayed(latency);
    return const [
      EstimateProductModel(
        id: 'p1',
        name: 'Công tắc cảm ứng 3 nút Wi-Fi',
        sku: 'HG-SW3-WF',
        dealerPrice: 450000,
        quantity: 4,
      ),
      EstimateProductModel(
        id: 'p2',
        name: 'Bộ điều khiển trung tâm Zigbee/BLE',
        sku: 'HG-HUB-PRO',
        dealerPrice: 1250000,
        quantity: 1,
      ),
      EstimateProductModel(
        id: 'p3',
        name: 'Cảm biến cửa thông minh',
        sku: 'HG-DOOR-01',
        dealerPrice: 220000,
        quantity: 2,
      ),
      EstimateProductModel(
        id: 'p4',
        name: 'Ổ cắm âm tường thông minh',
        sku: 'HG-SKT-16A',
        dealerPrice: 380000,
      ),
    ];
  }

  @override
  Future<double> fetchDealerDiscountRate() async => 0.1;

  @override
  Future<String> submitEstimate(List<EstimateProductModel> items) async {
    await Future<void>.delayed(latency);
    return '#DH-MOCK-${DateTime.now().millisecondsSinceEpoch % 10000}';
  }
}
