import 'package:flutter_test_api/domain/models/category.dart';
import 'package:flutter_test_api/ui/core/view_models/command.dart';

extension CategoryNames on Command<List<Category>> {
  String? nameOf(String categoryId) => {
    for (final category in value ?? const <Category>[])
      category.id: category.name,
  }[categoryId];
}
