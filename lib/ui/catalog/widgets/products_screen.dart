import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test_api/domain/models/product.dart';
import 'package:flutter_test_api/routing/routes.dart';
import 'package:flutter_test_api/ui/catalog/view_models/category_names.dart';
import 'package:flutter_test_api/ui/catalog/view_models/products_view_model.dart';
import 'package:flutter_test_api/ui/catalog/widgets/category_choices.dart';
import 'package:flutter_test_api/ui/core/widgets/app_sheet.dart';
import 'package:flutter_test_api/ui/core/widgets/leading_box.dart';
import 'package:flutter_test_api/ui/core/widgets/list_row.dart';
import 'package:flutter_test_api/ui/core/widgets/paged_list_view.dart';
import 'package:flutter_test_api/ui/core/widgets/tab_app_bar.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class ProductsScreen extends StatelessWidget {
  const ProductsScreen({super.key, required this.orgId});

  final String orgId;

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (context) =>
        ProductsViewModel(context.read(), orgId)..categories.execute(),
    child: const _ProductsView(),
  );
}

class _ProductsView extends StatefulWidget {
  const _ProductsView();

  @override
  State<_ProductsView> createState() => _ProductsViewState();
}

class _ProductsViewState extends State<_ProductsView> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _clearSearch() {
    _search.clear();
    context.read<ProductsViewModel>().clearSearch();
  }

  void _chooseCategory() {
    final viewModel = context.read<ProductsViewModel>();
    showAppSheet<void>(
      context,
      title: 'Danh mục',
      builder: (_) => CategoryChoices(viewModel: viewModel),
    );
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<ProductsViewModel>();
    final theme = Theme.of(context);
    return Scaffold(
      appBar: TabAppBar(title: 'Hàng hóa'),
      body: Column(
        children: [
          Padding(
            padding: const .fromLTRB(20, 8, 20, 8),
            child: ValueListenableBuilder(
              valueListenable: _search,
              builder: (context, value, _) => TextField(
                controller: _search,
                onChanged: viewModel.search,
                textInputAction: .search,
                autocorrect: false,
                inputFormatters: [LengthLimitingTextInputFormatter(100)],
                decoration: InputDecoration(
                  labelText: 'Tên, mã, barcode',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: value.text.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Xóa từ khóa',
                          icon: const Icon(Icons.close),
                          onPressed: _clearSearch,
                        ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const .fromLTRB(20, 0, 20, 4),
            child: Align(
              alignment: .centerLeft,
              child: TextButton.icon(
                style: TextButton.styleFrom(
                  minimumSize: const Size(48, 40),
                  padding: const .symmetric(horizontal: 14, vertical: 8),
                  backgroundColor: theme.colorScheme.surface,
                  foregroundColor: theme.colorScheme.onSurface,
                  side: BorderSide(color: theme.colorScheme.outlineVariant),
                  shape: const StadiumBorder(),
                  textStyle: theme.textTheme.bodySmall?.copyWith(
                    fontWeight: .w500,
                  ),
                ),
                iconAlignment: .end,
                icon: const Icon(Icons.expand_more),
                label: Text(viewModel.category?.name ?? 'Tất cả danh mục'),
                onPressed: _chooseCategory,
              ),
            ),
          ),
          Expanded(
            child: ListenableBuilder(
              listenable: viewModel.categories,
              builder: (context, _) => PagedListView<Product>(
                list: viewModel.products,
                onRefresh: viewModel.refresh,
                emptyMessage: switch ((
                  viewModel.query,
                  viewModel.category?.name,
                )) {
                  ('', null) => 'Chưa có hàng nào được đăng bán.',
                  ('', final category?) =>
                    'Chưa có hàng nào trong danh mục $category.',
                  (final query, null) => 'Không có hàng nào khớp với "$query".',
                  (final query, final category?) =>
                    'Không có hàng nào khớp với "$query" '
                        'trong danh mục $category.',
                },
                itemBuilder: (context, product) => _ProductRow(
                  product: product,
                  categoryName: viewModel.categories.nameOf(product.categoryId),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProductRow extends StatelessWidget {
  const _ProductRow({required this.product, required this.categoryName});

  final Product product;
  final String? categoryName;

  @override
  Widget build(BuildContext context) {
    final codes = switch (product.skus) {
      [] => null,
      [final only] => only.code,
      [final first, ...final others] =>
        '${first.code} và ${others.length} mã khác',
    };
    return ListRow(
      leading: Monogram(product.name),
      title: product.name,
      subtitle: [?codes, ?categoryName].join('\n'),
      onTap: () => context.go(Routes.product(product.id)),
    );
  }
}
