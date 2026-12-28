import 'dart:async';

import 'package:flutter/foundation.dart' hide Category;
import 'package:flutter_test_api/domain/models/category.dart';
import 'package:flutter_test_api/domain/models/product.dart';
import 'package:flutter_test_api/domain/repositories/catalog_repository.dart';
import 'package:flutter_test_api/ui/core/view_models/command.dart';
import 'package:flutter_test_api/ui/core/view_models/paged_list.dart';

typedef CategoryNode = ({Category category, int depth});

class ProductsViewModel extends ChangeNotifier {
  ProductsViewModel(this._catalog, this._orgId);

  static const _searchDelay = Duration(milliseconds: 350);

  final CatalogRepository _catalog;
  final String _orgId;

  late final categories = Command0(() => _catalog.categories(_orgId));

  String _query = '';
  Category? _category;
  Timer? _debounce;
  late PagedList<Product> _products = _createProducts();

  String get query => _query;

  Category? get category => _category;

  PagedList<Product> get products => _products;

  List<CategoryNode> get categoryTree {
    final all = categories.value ?? const <Category>[];
    final ids = {for (final category in all) category.id};
    final children = <String?, List<Category>>{};
    for (final category in all) {
      final parentId = ids.contains(category.parentId)
          ? category.parentId
          : null;
      (children[parentId] ??= []).add(category);
    }
    List<CategoryNode> walk(String? parentId, int depth) => [
      for (final category in children[parentId] ?? const <Category>[]) ...[
        (category: category, depth: depth),
        ...walk(category.id, depth + 1),
      ],
    ];
    return walk(null, 0);
  }

  Future<void> refresh() =>
      Future.wait<void>([_products.refresh(), categories.execute()]);

  void search(String text) {
    _debounce?.cancel();
    _debounce = Timer(_searchDelay, () => _filter(text.trim(), _category));
  }

  void clearSearch() {
    _debounce?.cancel();
    _filter('', _category);
  }

  void selectCategory(Category? category) => _filter(_query, category);

  void _filter(String query, Category? category) {
    if (query == _query && category?.id == _category?.id) return;
    _query = query;
    _category = category;
    _products.dispose();
    _products = _createProducts();
    notifyListeners();
  }

  PagedList<Product> _createProducts() => PagedList(
    (cursor) => _catalog.products(
      _orgId,
      query: _query.isEmpty ? null : _query,
      categoryId: _category?.id,
      cursor: cursor,
    ),
  )..refresh();

  @override
  void dispose() {
    _debounce?.cancel();
    _products.dispose();
    categories.dispose();
    super.dispose();
  }
}
