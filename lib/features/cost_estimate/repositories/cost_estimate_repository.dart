import 'package:flutter_test_api/features/cost_estimate/models/estimate_product_model.dart';

abstract interface class CostEstimateRepository {
  /// Danh mục sản phẩm đại lý được phép đặt.
  Future<List<EstimateProductModel>> fetchDealerCatalog();

  /// Tỉ lệ chiết khấu theo hạng đại lý (0.1 = 10%).
  Future<double> fetchDealerDiscountRate();

  /// Gửi đơn dự kiến lên hãng, trả về mã đơn.
  Future<String> submitEstimate(List<EstimateProductModel> items);
}
