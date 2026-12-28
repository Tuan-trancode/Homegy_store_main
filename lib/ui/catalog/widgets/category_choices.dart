import 'package:flutter/material.dart';
import 'package:flutter_test_api/domain/models/category.dart';
import 'package:flutter_test_api/ui/catalog/view_models/products_view_model.dart';
import 'package:flutter_test_api/ui/core/widgets/async_content.dart';
import 'package:flutter_test_api/ui/core/widgets/choice_row.dart';

class CategoryChoices extends StatelessWidget {
  const CategoryChoices({super.key, required this.viewModel});

  final ProductsViewModel viewModel;

  void _select(BuildContext context, Category? category) {
    viewModel.selectCategory(category);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: Column(
      crossAxisAlignment: .stretch,
      mainAxisSize: .min,
      children: [
        ChoiceRow(
          title: 'Tất cả',
          selected: viewModel.category == null,
          onTap: () => _select(context, null),
        ),
        AsyncContent(
          command: viewModel.categories,
          onRetry: viewModel.categories.execute,
          builder: (context, _) => Column(
            crossAxisAlignment: .stretch,
            mainAxisSize: .min,
            children: [
              for (final (:category, :depth) in viewModel.categoryTree) ...[
                const Divider(height: 1),
                Padding(
                  padding: .only(left: depth * 24),
                  child: ChoiceRow(
                    title: category.name,
                    selected: category.id == viewModel.category?.id,
                    onTap: () => _select(context, category),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    ),
  );
}
