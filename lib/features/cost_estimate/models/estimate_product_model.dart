/// Sản phẩm trong danh mục đại lý kèm số lượng dự kiến đặt.
class EstimateProductModel {
  final String id;
  final String name;
  final String sku;
  final int dealerPrice;
  final int quantity;

  const EstimateProductModel({
    required this.id,
    required this.name,
    required this.sku,
    required this.dealerPrice,
    this.quantity = 0,
  });

  int get lineTotal => dealerPrice * quantity;

  factory EstimateProductModel.fromJson(Map<String, dynamic> json) {
    return EstimateProductModel(
      id: json['id'].toString(),
      name: json['name'] as String? ?? '',
      sku: json['sku'] as String? ?? '',
      dealerPrice: (json['dealerPrice'] as num?)?.toInt() ?? 0,
      quantity: (json['quantity'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toOrderLineJson() => {
    'productId': id,
    'quantity': quantity,
  };

  EstimateProductModel copyWith({int? quantity}) {
    return EstimateProductModel(
      id: id,
      name: name,
      sku: sku,
      dealerPrice: dealerPrice,
      quantity: quantity ?? this.quantity,
    );
  }
}
