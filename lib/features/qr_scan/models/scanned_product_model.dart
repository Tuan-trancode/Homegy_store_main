/// Thiết bị đã được quét/nhập serial vào kho đại lý.
class ScannedProductModel {
  final String serial;
  final String productName;
  final DateTime scannedAt;

  const ScannedProductModel({
    required this.serial,
    required this.productName,
    required this.scannedAt,
  });

  factory ScannedProductModel.fromJson(Map<String, dynamic> json) {
    return ScannedProductModel(
      serial: json['serial'] as String? ?? '',
      productName: json['productName'] as String? ?? '',
      scannedAt:
          DateTime.tryParse(json['scannedAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}
