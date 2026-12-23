import 'package:flutter_test_api/data/dtos/catalog_dto.dart';
import 'package:flutter_test_api/data/dtos/json.dart';
import 'package:flutter_test_api/data/dtos/paged_dto.dart';
import 'package:flutter_test_api/data/services/api_client.dart';
import 'package:flutter_test_api/domain/models/category.dart';
import 'package:flutter_test_api/domain/models/paged.dart';
import 'package:flutter_test_api/domain/models/product.dart';
import 'package:flutter_test_api/domain/repositories/catalog_repository.dart';
import 'package:flutter_test_api/utils/result.dart';

class CatalogRepositoryImpl implements CatalogRepository {
  const CatalogRepositoryImpl(this._api);

  final ApiClient _api;

  @override
  Future<Result<List<Category>>> categories(String orgId) => _api.get(
    '${_path(orgId)}/categories',
    (json) => json.readList('items', (item) => CategoryDto(item).toEntity()),
  );

  @override
  Future<Result<Paged<Product>>> products(
    String orgId, {
    String? query,
    String? categoryId,
    String? cursor,
  }) => _api.get(
    '${_path(orgId)}/products',
    (json) => PagedDto(json).toEntity((item) => ProductDto(item).toEntity()),
    query: {'q': ?query, 'categoryId': ?categoryId, 'cursor': ?cursor},
  );

  @override
  Future<Result<Product>> product(String orgId, String productId) => _api.get(
    '${_path(orgId)}/products/${Uri.encodeComponent(productId)}',
    (json) => ProductDto(json).toEntity(),
  );

  static String _path(String orgId) =>
      'orgs/${Uri.encodeComponent(orgId)}/catalog';
}
