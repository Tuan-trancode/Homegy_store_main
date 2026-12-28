import 'package:flutter/foundation.dart';
import 'package:flutter_test_api/domain/models/app_failure.dart';
import 'package:flutter_test_api/domain/models/product.dart';
import 'package:flutter_test_api/domain/repositories/catalog_repository.dart';
import 'package:flutter_test_api/ui/core/view_models/command.dart';
import 'package:flutter_test_api/utils/result.dart';

class ProductDetailViewModel extends ChangeNotifier {
  ProductDetailViewModel(this._catalog, this._orgId, this._productId);

  final CatalogRepository _catalog;
  final String _orgId;
  final String _productId;

  late final load = Command0(_load);
  late final categories = Command0(() => _catalog.categories(_orgId));

  Future<void> refresh() =>
      Future.wait<void>([load.execute(), categories.execute()]);

  Future<Result<Product>> _load() async {
    final result = await _catalog.product(_orgId, _productId);
    if (result case Error(failure: AppFailure(kind: .notFound))) {
      return const .error(
        AppFailure(
          .notFound,
          'Hàng này đã ngừng bán hoặc không còn trong danh mục.',
        ),
      );
    }
    return result;
  }

  @override
  void dispose() {
    load.dispose();
    categories.dispose();
    super.dispose();
  }
}
