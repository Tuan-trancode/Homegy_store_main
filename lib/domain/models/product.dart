enum TrackingMode { serialQr, quantity }

final class ProductSpec {
  const ProductSpec({required this.name, required this.value});

  final String name;
  final String value;
}

final class Sku {
  const Sku({
    required this.code,
    required this.attributes,
    required this.barcode,
    required this.caseQuantity,
    required this.trackingMode,
  });

  final String code;
  final Map<String, String> attributes;
  final String? barcode;
  final int? caseQuantity;
  final TrackingMode trackingMode;
}

final class Product {
  const Product({
    required this.id,
    required this.categoryId,
    required this.name,
    required this.description,
    required this.specs,
    required this.installationGuide,
    required this.warrantyMonths,
    required this.vatRate,
    required this.skus,
  });

  final String id;
  final String categoryId;
  final String name;
  final String? description;
  final List<ProductSpec> specs;
  final String? installationGuide;
  final int warrantyMonths;
  final String vatRate;
  final List<Sku> skus;
}
