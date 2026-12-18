class InventoryItemModel {
  final String productName;
  final int quantity;

  const InventoryItemModel({required this.productName, required this.quantity});

  factory InventoryItemModel.fromJson(Map<String, dynamic> json) {
    return InventoryItemModel(
      productName: json['productName'] as String? ?? '',
      quantity: (json['quantity'] as num?)?.toInt() ?? 0,
    );
  }
}
