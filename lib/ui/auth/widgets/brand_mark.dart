import 'package:flutter/material.dart';
import 'package:flutter_test_api/ui/core/themes/app_theme.dart';

class BrandMark extends StatelessWidget {
  const BrandMark({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final brand = theme.extension<BrandColors>()!;
    return ExcludeSemantics(
      child: Container(
        width: 56,
        height: 56,
        alignment: .center,
        decoration: ShapeDecoration(
          color: brand.brand,
          shape: const RoundedRectangleBorder(
            borderRadius: .all(.circular(16)),
          ),
        ),
        child: Text(
          'H',
          textScaler: .noScaling,
          style: theme.textTheme.headlineMedium?.copyWith(color: brand.onBrand),
        ),
      ),
    );
  }
}
