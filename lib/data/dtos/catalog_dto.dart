import 'package:flutter_test_api/data/dtos/json.dart';
import 'package:flutter_test_api/domain/models/category.dart';
import 'package:flutter_test_api/domain/models/product.dart';

extension type CategoryDto(Json json) {
  Category toEntity() => Category(
    id: json['id'] as String,
    parentId: json['parentId'] as String?,
    name: json['name'] as String,
  );
}

extension type ProductDto(Json json) {
  Product toEntity() => Product(
    id: json['id'] as String,
    categoryId: json['categoryId'] as String,
    name: json['name'] as String,
    description: json['description'] as String?,
    specs: json.readList('specs', (item) => ProductSpecDto(item).toEntity()),
    installationGuide: json['installationGuide'] as String?,
    warrantyMonths: json['warrantyMonths'] as int,
    vatRate: json['vatRate'] as String,
    skus: json.readList('skus', (item) => SkuDto(item).toEntity()),
  );
}

extension type ProductSpecDto(Json json) {
  ProductSpec toEntity() =>
      ProductSpec(name: json['name'] as String, value: json['value'] as String);
}

extension type SkuDto(Json json) {
  Sku toEntity() => Sku(
    code: json['code'] as String,
    attributes: Map.from(json['attributes'] as Json),
    barcode: json['barcode'] as String?,
    caseQuantity: json['caseQuantity'] as int?,
    trackingMode: json.readEnum('trackingMode', TrackingMode.values),
  );
}
