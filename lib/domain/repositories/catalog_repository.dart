import 'package:flutter_test_api/domain/models/category.dart';
import 'package:flutter_test_api/domain/models/paged.dart';
import 'package:flutter_test_api/domain/models/product.dart';
import 'package:flutter_test_api/utils/result.dart';

abstract interface class CatalogRepository {
  Future<Result<List<Category>>> categories(String orgId);

  Future<Result<Paged<Product>>> products(
    String orgId, {
    String? query,
    String? categoryId,
    String? cursor,
  });

  Future<Result<Product>> product(String orgId, String productId);
}
